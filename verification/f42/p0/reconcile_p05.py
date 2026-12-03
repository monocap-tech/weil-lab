"""F42 P0.5 offline receipt census. Run with a directory of exact named ZIPs.
No Lean execution, no admission, no inference of full bank or payment validity.
"""
import hashlib,json,re,sys,zipfile
from pathlib import Path
from contextlib import ExitStack
ROOT=Path(sys.argv[1])
PINS={
'nf677-audit.zip':(14533476292,'d8201576254ece23510ef5dfc6a939007311f7cbeac2140e27b4142b96f49a4a'),
'nf677-shard0.zip':(14533595180,'92f8c84095afc5081329c778baae032dc6a712b40543ba87e47278537cb423c0'),
'nf677-shard1.zip':(14533099226,'ff75e038a5b6d6a6329e0ef9c783b9b061403956fab508b988fa344ad92ce156'),
'nf677-shard2.zip':(14532988743,'e94bcc9eb89332be001f6f93a976fa11057f36c87957615df6fff6ee7f9f991e'),
'nf677-shard3.zip':(14533254243,'0a4ff77dca9cdd4fee5c3b64b20b61e2bbb813196c50af8a7ca194794600b014'),
'nf697-audit.zip':(14572123915,'d31cc2f5354464faf26eade4f88a80be956dfb893e9dbef35c3c13eb1b94498a'),
'nf699-audit.zip':(14582382415,'049a693445a0104c2c31a47839df5949f9f1822724bae7a8ec84dd017541882f'),
'nf701-audit.zip':(14586746997,'bc7fb45daef3bda44b7469761960c17059a1da3a0ea3be4235429e38b154e6b0'),
'nf705-audit.zip':(14594210703,'39bf39110ed79e0ea7daca68bc8367272305ccf64504a9ddfc1440c67da66f68'),
'nf639-scalar-source.zip':(14472975687,'7c4e6f03364ed0290a54683c5b52688a0478a32ae00625b3e5f6f4231ad54582'),
'nf690-bank-payload.zip':(14558233793,'2327fbf952d4894c9f28f81cad9e94d226c93131d9ef2fafa14c35f482211b70')}
ALLOWED={'propext','Classical.choice','Quot.sound'}
sha=lambda b:hashlib.sha256(b).hexdigest()
assert __debug__
with ExitStack() as es:
    zs={}
    for n,(aid,d) in PINS.items():
        with (ROOT/n).open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==d,n
        z=es.enter_context(zipfile.ZipFile(ROOT/n))
        assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None,n
        zs[n]=z
    read=lambda n,m:json.loads(zs[n].read(m))
    a=read('nf677-audit.zip','nf677-complete-scalar-audit.json')
    assert a['scalar_gate_count']==242 and a['inequality_count']==726
    rows=[]
    for j,(lo,hi) in enumerate([(0,60),(61,120),(121,181),(182,241)]):
        n=f'nf677-shard{j}.zip'
        r=read(n,'nf677-shard-audit.json')
        assert (r['first'],r['last'])==(lo,hi)
        assert r['original_manifest_sha256']==a['original_manifest_sha256']
        assert [x['row'] for x in r['rows']]==list(range(lo,hi+1))
        log=zs[n].read('nf677-axioms.log').decode()
        matches=re.findall(r"'(WeilDefect\.nf639Row\d{3}Check)' depends on axioms: \[([^\]]*)\]",log)
        assert len(matches)==len(r['rows'])
        assert {k:set(x.strip() for x in v.split(',')) for k,v in matches}=={x['theorem']:set(x['axioms']) for x in r['rows']}
        assert all(x['theorem']==f"WeilDefect.nf639Row{x['row']:03d}Check" and set(x['axioms'])<=ALLOWED for x in r['rows'])
        assert sha(zs[n].read('WeilDefect/Generated/NF639/nf654-preflight.json'))==r['preflight_sha256']
        rows+=r['rows']
    assert rows==a['rows'] and [x['row'] for x in rows]==list(range(242))
    z=zs['nf639-scalar-source.zip']; raw=z.read('manifest.json')
    assert sha(raw)==a['original_manifest_sha256']
    manifest=json.loads(raw); fm={x['file']:x['sha256'] for x in manifest['files']}
    for r in rows:
        n=f"Row{r['row']:03d}.lean"
        assert fm[n]==r['source_sha256']==sha(z.read(n))
    z=zs['nf690-bank-payload.zip'];raw=z.read('manifest.json')
    assert sha(raw)=='8d064584205c62907a397ebc854630a5481a675923648dcdcb7c4051af218bf7'
    m=json.loads(raw)
    assert len(m['files'])==493 and set(z.namelist())=={'manifest.json'}|{x['file'] for x in m['files']}
    for x in m['files']:
        v=z.read(x['file']);assert len(v)==x['bytes'] and sha(v)==x['sha256']
    slots={r['index']:r for r in m['slots']}
    assert len(m['slots'])==len(slots)==7835 and set(slots)==set(range(7835))
    assert sum(r['rows'] for r in slots.values())==37994
    union={}; counts=[]
    for n,count,nn in [(697,92,184),(699,306,612),(701,548,3288),(705,475,2850)]:
        r=read(f'nf{n}-audit.zip',f'nf{n}-complete-audit.json')
        assert len(r['records'])==count and len(r['theorems'])==nn
        assert all(set(v)<=ALLOWED for v in r['theorems'].values())
        for x in r['records']:
            i=x['index'];assert i not in union
            assert all(x[k]==slots[i][k] for k in ('index','key','rows','chunk','offset'))
            if n in (697,699):
                for suffix in ('PayloadEq','Concrete'):
                    assert sum(k.endswith(x['module']+suffix) for k in r['theorems'])==1
            else:
                assert all(f"nf{n}{x['module']}{s}" in r['theorems'] for s in ('Key','Length','RowsEq','Sound','PayloadEq','Concrete'))
            union[i]=x
        counts.append(dict(stage=n,tables=count,named_reports=nn))
    assert len(union)==1421 and sum(x['rows'] for x in union.values())==7489
    print(json.dumps(dict(schema='F42-P0.5-receipt-census-v1',scalar_rows=242,scalar_inequalities=726,bank_source_files=493,bank_tables=7835,bank_rows=37994,reconciled_tables=1421,reconciled_moment_rows=7489,unreconciled_tables=6414,unreconciled_moment_rows=30505,counts=counts,concrete_slot_indices=sorted(union),admission=False),indent=2))
