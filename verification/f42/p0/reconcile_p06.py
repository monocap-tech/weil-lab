"""F42 P0.6: local moment proof vs literal original payload census; no Lean admission."""
import sys,json,hashlib,zipfile,re
from pathlib import Path
from fractions import Fraction
from contextlib import ExitStack
root=Path(sys.argv[1]); assert __debug__
pins={
'nf690-bank-payload.zip':'2327fbf952d4894c9f28f81cad9e94d226c93131d9ef2fafa14c35f482211b70',
'nf697-audit.zip':'d31cc2f5354464faf26eade4f88a80be956dfb893e9dbef35c3c13eb1b94498a',
'nf699-audit.zip':'049a693445a0104c2c31a47839df5949f9f1822724bae7a8ec84dd017541882f',
'nf701-audit.zip':'bc7fb45daef3bda44b7469761960c17059a1da3a0ea3be4235429e38b154e6b0',
'nf705-audit.zip':'39bf39110ed79e0ea7daca68bc8367272305ccf64504a9ddfc1440c67da66f68',
'nf698-phase-audit.zip':'c77d19cf60e19e612a634c0a9225c79ed31952c94412347c2cd8b57c6c482a58',
'nf698-phase-source.zip':'e5ccb75d630fdc10446660d357b7956ff31d55482fc6f40f60617147c054a8ee',
'nf703-phase-audit.zip':'630efe588bd8cc8481013243c04e9d7e164e6553e364a530f44b1d158f6f8828',
'nf703-phase-source.zip':'fba35eada4a0614260109add6e3762b90447bf047541817c7529348121f33ab3',
'nf690-pilot-audit.zip':'1f7392807803a10d255a3f0be925cae27ec04c8fc18a11c4d5d6fa54db0c50be',
'nf690-pilot-source.zip':'57af0e995f5c226454d87d8f3f5876149fa51773f40081cb0a0656bf5688ed71'}
sha=lambda b:hashlib.sha256(b).hexdigest()
allowed={'propext','Classical.choice','Quot.sound'}
with ExitStack() as es:
 z={}
 for n,d in pins.items():
  with (root/n).open('rb') as f: assert hashlib.file_digest(f,'sha256').hexdigest()==d,n
  a=es.enter_context(zipfile.ZipFile(root/n));assert a.testzip() is None and len(set(a.namelist()))==len(a.namelist());z[n]=a
 bank=z['nf690-bank-payload.zip']; raw=bank.read('manifest.json'); m=json.loads(raw);assert sha(raw)=='8d064584205c62907a397ebc854630a5481a675923648dcdcb7c4051af218bf7'
 slots={r['index']:r for r in m['slots']};keys={tuple(r['key']):r for r in m['slots']};assert len(slots)==len(keys)==7835 and set(slots)==set(range(7835))
 concrete=set()
 for n in (697,699,701,705):
  a=json.loads(z[f'nf{n}-audit.zip'].read(f'nf{n}-complete-audit.json'))
  for r in a['records']:
   i=r['index'];assert i not in concrete and all(r[k]==slots[i][k] for k in ('key','rows','chunk','offset'));concrete.add(i)
 assert len(concrete)==1421
 # Extract exact literal row arrays, not evaluated approximations.
 chunks={}
 def payload(r):
  c=r['chunk']
  if c not in chunks:
   s=bank.read(c+'.lean').decode(); chunks[c]=re.findall(r'^  #\[\n(.*?)^  \]',s,re.M|re.S)
  return chunks[c][r['offset']].strip()
 locals_={};stages={}; plan=None
 for n,count,rows in [(698,930,4255),(703,1442,5443)]:
  a=json.loads(z[f'nf{n}-phase-audit.zip'].read(f'nf{n}-complete-audit.json'));src=z[f'nf{n}-phase-source.zip'];prefix=f'NF{n}/';raw=src.read(prefix+'manifest.json');mf=json.loads(raw)
  assert sha(raw)==a['manifest_sha256']; fm={x['file']:x['sha256'] for x in mf['files']};assert len(fm)==len(mf['files'])
  for f,d in fm.items():assert sha(src.read(prefix+f))==d
  groups={r['group']:r for r in mf['groups']};assert len(groups)==len(a['tables'])==count and {x['group'] for x in a['tables']}==set(groups)
  assert a['new_rows']==mf['rows']==rows==sum(x['rows'] for x in a['tables'])
  assert a['selected_families']==mf['selected_families']
  found=set()
  for r in a['tables']:
   g=r['group'];assert all(r[k]==v for k,v in groups[g].items());assert r['theorem']==f'nf{n}{g}Moment' and set(r['axioms'])<=allowed
   data=src.read(prefix+g+'.lean');assert sha(data)==r['sha256']==fm[g+'.lean'];s=data.decode();slot=keys[tuple(r['key'])];i=slot['index'];assert i not in locals_ and slot['rows']==r['rows']
   h=re.search(r'def nf'+str(n)+g+r'Table : NF624KeyTable := ⟨⟨\((-?\d+/\d+):ℚ\),\((-?\d+/\d+):ℚ\)⟩, #\[\n(.*?)\n  \]⟩',s,re.S)
   assert h,(n,g);assert tuple(map(Fraction,h.group(1,2)))==tuple(map(Fraction,r['key']));assert h.group(3).strip()==payload(slot),(n,g,i)
   assert f'theorem {r["theorem"]} (n : ℕ)' in s
   locals_[i]=(n,g);found.add(i)
  stages[n]={'tables':len(found),'rows':rows,'already_concrete':len(found&concrete),'local_only':len(found-concrete),'source_files':len(fm)}
  raw=src.read(prefix+'full-phase-plan.json');assert sha(raw)==mf['full_plan_sha256'];plan=json.loads(raw)
  plan_keys={tuple(k['key']):k['rows'] for f in plan['families_ranked_by_rows'] for k in f['keys']};assert len(plan_keys)==7835 and plan_keys=={k:r['rows'] for k,r in keys.items()}
 # Pilot is a local table proof, not itself an actual full-bank read theorem.
 a=json.loads(z['nf690-pilot-audit.zip'].read('nf690-audit.json'));assert a['manifest_sha256']==sha(bank.read('manifest.json')) and len(a['theorems'])==14 and all(set(v)<=allowed for v in a['theorems'].values())
 assert {'neutralNF690OriginalPhysical_of_tables','neutralNF690AllMoments_of_tables','nf690CrossSumSound'}<=set(a['theorems'])
 p=z['nf690-pilot-source.zip'];assert p.read('NF690/manifest.json')==bank.read('manifest.json') and p.read('NF690/Chunk017.lean')==bank.read('Chunk017.lean')
 assert 'neutralNF690TableSound (neutralNF690Table nf687Read nf690PilotRows 273)' in p.read('NF690/Pilot.lean').decode()
 i=m['pilot_index'];assert i==273;pilot_new=i not in concrete and i not in locals_
 covered=concrete|set(locals_)|{i};missing=set(slots)-covered
 families=[(g['abs_phase'],{keys[tuple(k['key'])]['index'] for k in g['keys']}) for g in plan['families_ranked_by_rows']]
 assert len(families)==639 and all(not (v&missing) or v<=missing for _,v in families)
 residual_families=[q for q,v in families if v&missing]
 print(json.dumps({'schema':'F42-P0.6-phase-census-v1','concrete':len(concrete),'local_only':len(covered-concrete),'pilot_already_concrete':i in concrete,'pilot_new':pilot_new,'covered':len(covered),'covered_rows':sum(slots[i]['rows'] for i in covered),'unreconciled':len(missing),'unreconciled_rows':sum(slots[i]['rows'] for i in missing),'stages':stages,'unreconciled_families':residual_families,'local_only_slots':sorted(covered-concrete),'unreconciled_slots':sorted(missing),'admission':False},indent=2))
