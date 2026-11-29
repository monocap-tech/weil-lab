"""Verify coverage and compact deterministic receipts, retaining full local JSON."""
import json,hashlib
from clip_batch import root,tasks,pinned
labels=['value','constant','harmonic_plus']; maxima={k:0 for k in labels}; oldmax={k:0 for k in labels}
expected=tasks(); assert len(expected)==26
for name in ('coarse','refined'):
    out=[]
    for nm,clip,n in expected:
        if nm!=name:continue
        p=root/'clip_batch'/f'{nm}_{clip}.json'; b=p.read_bytes();r=json.loads(b)
        assert (r['name'],r['clip'],r['n'])==(nm,clip,n) and r['length']==262144 and r['scale']==str(10**40) and r['twiddle_radius']=='655354' and r['root_radius']=='2'
        assert [x['component'] for x in r['transforms']]==labels
        for x in r['transforms']:
            assert len(x['stage_radii'])==18 and x['stage_radii'][-1]==x['radius'] and len(x['centre_sha256'])==64
            assert all(int(t)>0 for t in x['stage_radii']);maxima[x['component']]=max(maxima[x['component']],int(x['radius']))
        out.append(dict(name=nm,clip=clip,n=n,full_receipt_sha256=hashlib.sha256(b).hexdigest(),transforms=[{k:x[k] for k in ('component','radius','stage_radii','centre_sha256','max_centre_l1')} for x in r['transforms']]))
    assert len(out)==13
    for j in range(0,len(out),4):
        (root/f'clip_{name}_{j}.jsonl').write_text(''.join(json.dumps(x,separators=(',',':'))+'\n' for x in out[j:j+4]))
for name,sha in [('coarse','f1f6b58d84826643381d8b1628c89f99a561d417'),('refined','279a0166e9ba2efac0b5a270259268e713963156')]:
    lines=[json.loads(x) for x in pinned(root/f'fft_{name}_clip.jsonl',sha).splitlines()]
    for x in lines[1:]:oldmax[x['component']]=max(oldmax[x['component']],int(x['radius']))
print(json.dumps(dict(new_cases=26,previous_cases=2,covered_cases=28,new_transforms=78,clipped_transforms=84,scale=str(10**40),new_max_radius=maxima,all_clipped_max_radius={k:max(maxima[k],oldmax[k]) for k in labels},new_outputs=78*262144,clipped_outputs=84*262144)))
