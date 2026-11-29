"""Bank24: source-pinned frozen resolution control and M32 Ritz screen."""
import sys,json,hashlib,base64,textwrap
from pathlib import Path
import numpy as np
ROOT=Path('/mnt/data')
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def source(path,sha):
    data=path.read_bytes();assert blob(data)==sha;return data.decode().rsplit("if __name__=='__main__':",1)[0]
def main(root,name,mode,Q,K):
    root=Path(root);p=root/'bank23/nested.py';src=source(p,'f3443d4202f40ecfed9336b770e0cb419c7826d1');ns={'__file__':str(p)};exec(compile(src,str(p),'exec'),ns)
    d=ns['mod'](root/'bank17/diagonal_screen.py','a5b3f84b3f818390f1b9c732a3f4dc48ca8d196e','bank17');r=ns['mod'](root/'bank19/ritz.py','b9c159a8a084fc44255f38db6f4fdb6bffc452d3','bank19');s=ns['mod'](root/'bank22/physical_residual.py','173b44ea17de0bbc94ce808b14a584a4580aa7a2','bank22');s.safety();pn=d.load_parent(root/'bank17_inputs');z,_,_=d.load(root/'bank17_inputs',name)
    bh,sh={'coarse':('326cc858683fae77fe3245559b41644130608375','1d6619f249451bc7d152576efccbcc8c2acde2b3a6b047aaef1cfc66909c31d6'),'refined':('c7e140c46ee23df809a6b08c4d68a33fa87e77ac','2e64882d66563aba53e094a1b4cc0f102a303304b793458cf072fb6c4f3e98d9')}[name];c16=ns['read_carrier'](root/'bank23'/f'{name}_M16.b64',bh,sh,16)
    dest=Path(__file__).parent/f'{name}_M32.b64';meta=dest.with_suffix('.json')
    if mode=='train':
        assert K>=64;r.M=32;c32=r.train(pn,z,Q,K);raw=c32.astype('<f8').tobytes();dest.write_text('\n'.join(textwrap.wrap(base64.b64encode(raw).decode(),512))+'\n');m=dict(blob=blob(dest.read_bytes()),raw_sha256=hashlib.sha256(raw).hexdigest(),Q=Q,K=K);meta.write_text(json.dumps(m)+'\n');print(json.dumps(m),flush=True);return
    # Freeze original M16; for resolution control evaluate it twice on same grid.
    # Reuse inherited numerical routine, changing only the two profile resolutions.
    second=16 if mode=='control' else 32
    if mode=='control':c32=c16
    else:
        m=json.loads(meta.read_text());c32=ns['read_carrier'](dest,m['blob'],m['raw_sha256'],32)
    old='p8=ns[\'pack\'](expand(c8),Q,8);p16=ns[\'pack\'](expand(c16),Q,16)'
    new=f"p8=ns['pack'](expand(c8),Q,16);p16=ns['pack'](expand(c16),Q,{second})"
    assert src.count(old)==1;src=src.replace(old,new).replace('for M in (8,16,32):','for M in (16,32,64):').replace("['M8','M16']",f"['M16','M{second}']")
    # Preserve two physical resolutions, but avoid enormous padded FFT allocations by
    # splitting synthesis into blocks of parent-cell phase offsets when needed.
    exec(compile(src,str(p),'exec'),ns);ns['replay'](pn,z,c16,c32,Q,K)
if __name__=='__main__':main(*sys.argv[1:4],int(sys.argv[4]),int(sys.argv[5]))
