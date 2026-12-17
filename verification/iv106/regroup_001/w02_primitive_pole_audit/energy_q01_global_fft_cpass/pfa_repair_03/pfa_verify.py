import ast, hashlib, itertools, json, pathlib, re, types, zipfile, math
from fractions import Fraction
from collections import Counter
import generate_fft_production_staging as gen
P=pathlib.Path; root=P(__file__).resolve().parent; prefix=gen.PRE; Q=gen.Q
blob=lambda b:hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
files={p.stem[len(prefix):]:p for p in (root/'generated').glob('*.lean')}
order=['ProductionCore']
for k,count in [('AQ',6),('CQ',3),('AP',8),('CP',2)]:
 for i in range(count):
  lab=f'Prod{k}{i:02d}';order += ['ScaleData'+lab+'00','ScaleData'+lab,lab+'Check']
order+=['ProdRadii','ProdParentAssembly','ProdContrastAssembly']+[f'ScaleDataProdZ{i:02d}' for i in range(16)]+['ScaleDataProdZ']+[f'ProdTable{i:02d}' for i in range(64)]+['ProdTableAssembly','ProdControls']
assert len(order)==len(set(order))==len(files)==144 and set(order)==set(files)
sources={n:files[n].read_text() for n in order}
manifest={n:re.findall(r'^theorem (\w+)\b',sources[n],re.M) for n in order}
raw=(json.dumps(manifest,indent=2)+'\n').encode(); assert blob(raw)=='f5312b7c5ecb786485b17ea138310f9360811333'; (root/'FFT_PRODUCTION_STAGING_EXPECTED_NAMES.json').write_bytes(raw)
assert all(not re.search(r'\b(sorry|admit|axiom|native_decide|unsafe)\b',s) for s in sources.values())
assert sum(map(len,manifest.values()))==116 and sum(bool(v) for v in manifest.values())==89
imports={n:re.findall(r'^import WeilDefect\.Arithmetic\.'+prefix+r'(\w+)\s*$',sources[n],re.M) for n in order}
external=sorted(set(itertools.chain.from_iterable(imports.values()))-set(order)); assert external==['FixedWitnessAdapter','ScaleCore'],external
seen=set();visiting=set()
def visit(n):
 if n in seen:return
 assert n not in visiting
 visiting.add(n)
 for dep in imports[n]:
  if dep in files:visit(dep)
 visiting.remove(n);seen.add(n)
for n in order:visit(n)
assert len(seen)==144
# Actual generated declarations and the exact imported chunk owners.
parent=sources['ProdParentAssembly']; table=sources['ProdTableAssembly']; controls=sources['ProdControls']
def ids(s,n):return ast.literal_eval(re.search(r'^def '+Q+n+r' : List ℕ := (\[.*\])$',s,re.M).group(1))
aids,tids=ids(parent,'parentIds'),ids(table,'tableIds');m=int(re.search(r'^def '+Q+r'tableCount : ℕ := (\d+)$',table,re.M).group(1))
assert aids==list(range(8)) and tids==list(range(64)) and m==16384
assert [x for x in imports['ProdParentAssembly'] if x.startswith('ProdAP')]==[f'ProdAP{i:02d}Check' for i in aids]
assert imports['ProdTableAssembly']==[f'ProdTable{i:02d}' for i in tids]
for i in aids:assert f'({i*1024}+i.val)' in sources[f'ProdAP{i:02d}Check']
for i in tids:assert f'262144 {m} 256 {i*256} ' in sources[f'ProdTable{i:02d}']
assert Q+'parentIdsOK.2 c' in parent and Q+'parentSlots c i' in parent and Q+'parentFamily ⟨i/1024,hc⟩ ⟨i%1024,hr⟩' in parent
assert Q+'tableAttach '+Q+'tableIds '+Q+'tableCount' in table
assert Q+'coverage 8 ('+Q+'parentIds.take 7)' in controls
assert Q+'coverage 8 (0::'+Q+'parentIds.dropLast)' in controls
assert Q+'tableCoverage ('+Q+'tableIds.take 63)' in controls
assert Q+'tableCoverage (0::'+Q+'tableIds.dropLast)' in controls
assert Q+'tableCoverage '+Q+'tableIds ('+Q+'tableCount-1)' in controls
cov=lambda K,ls:len(ls)==K and all(i==v for i,v in enumerate(ls))
tcov=lambda ls,m:cov(64,ls) and m==256*len(ls)
mutations=[cov(8,aids[:-1]),cov(8,[0]+aids[:-1]),tcov(tids[:-1],m),tcov([0]+tids[:-1],m),tcov(tids,m-1)]
assert cov(8,aids) and tcov(tids,m) and not any(mutations)
# independent numerical reconciliation from exact authenticated original source
zp=P('/mnt/data/IV106_QAC_46829777028.zip');a,q,b=gen.extract(zp)
with zipfile.ZipFile(zp) as z:
 assert z.testzip() is None
 s=z.read('qwitness/'+prefix+'WitnessMass.lean').decode()
 def extract(k):
  blocks=re.findall(r'^private def coarse_'+k+r'_block_\d+ : .*? := (\[.*\])$',s,re.M)
  return sum([ast.literal_eval(x) for x in blocks],[])
 assert a==extract('A'); assert q==sum(extract('Q'),[])
 bdata=extract('B')
quant=lambda m:(math.floor(Fraction(m*10**40,2**87)),math.ceil(Fraction(m*10**40,2**87))-math.floor(Fraction(m*10**40,2**87)))
def rev(i,L):
 r=0
 for _ in range(L):r=(r<<1)|(i&1);i>>=1
 return r
def perm(ms,i,L):
 j=rev(i,L);return (quant(ms[j])[0],0) if j<len(ms) else (0,0)
def lits(n):return [(int(x),int(y)) for x,y in re.findall(r'\((-?\d+),(-?\d+)\)',sources[n].split('def ')[1].split(']\n')[0])] # not used for all tiles
# Literal lists isolated from lookup/default expressions.
def block(n):
 ls=re.findall(r' : List QGSPoint := \[\n(.*?)\n\]',sources[n],re.S)
 return [(int(x),int(y)) for l in ls for x,y in re.findall(r'\((-?\d+),(-?\d+)\)',l)]
counts={}
for kind,ms,ranges,L in [('AQ',a,[(i*128,min(128,665-i*128)) for i in range(6)],None),('CQ',q,[(0,32),(10608,32),(21248,32)],None),('AP',a,[(1024*i,1024) for i in range(8)],13),('CP',q,[(0,1024),(261120,1024)],18)]:
 count=0
 for i,(start,c) in enumerate(ranges):
  vals=block(f'ScaleDataProd{kind}{i:02d}00');want=[quant(ms[j]) if L is None else perm(ms,j,L) for j in range(start,start+c)]
  assert vals==want+[(0,0)]*(1024-c),(kind,i,len(vals))
  count+=c
 counts[kind]=count
zz=sum([block(f'ScaleDataProdZ{i:02d}') for i in range(16)],[]); assert len(zz)==16384 and zz[0]==(10**40,0)
x,y=gen.ROOT
for (u,v),(u1,v1) in zip(zz,zz[1:]):assert (u1,v1)==(math.floor(Fraction(u*x-v*y,10**40)),math.floor(Fraction(u*y+v*x,10**40)))
assert a[0]<0 and quant(a[0])[1]==1 and quant(a[0])!=quant(bdata[0]) and quant(q[10608])!=quant(q[10609]) and perm(a,16,13)!=perm(a,16,12)
assert max(quant(m)[1] for m in a)==max(quant(m)[1] for m in q)==1
fixture=json.loads((root/'fixture.json').read_text());assert fixture['parent']==a and fixture['table']==[list(z) for z in zz]; assert all(q[int(k)]==v for k,v in fixture['contrast_selected'].items())
# Actual authenticated runner function definitions, no module initialization or main.
runner=root/'run_fft_production_staging.py';tree=ast.parse(runner.read_text());mod=ast.Module(body=[n for n in tree.body if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef,ast.ClassDef))],type_ignores=[])
ev=root/'routing_tests';ev.mkdir(exist_ok=True)
G={'expected':manifest,'ev':ev};exec(compile(mod,str(runner),'exec'),G)
for n in order:G['verify_source'](n,files[n])
assemblies=[n for n in order if G['classify'](n)=='assembly'];assert len(assemblies)==6
pilots=['ProductionCore','ProdAQ00Check','ProdCQ00Check','ProdAP00Check','ProdCP00Check','ProdTable00','ProdTable01']
basebuilt=set();
def add(n):
 if n in basebuilt:return
 for d in imports[n]:
  if d in files:add(d)
 basebuilt.add(n)
for n in pilots:add(n)
assert len(basebuilt)==32, len(basebuilt)
nonassembly=basebuilt-set(assemblies)
# Cost categories chosen to be distinct; expected from independently summed inventory.
costs={'data':2,'quant':11,'perm':17,'table':23}; results={}
for n in nonassembly:
 c=costs[G['classify'](n)];results[n+'_build']={'seconds':c-1};results[n+'_audit']={'seconds':1}
G['time']=types.SimpleNamespace(time=lambda:1000);G['results']=results
records=[]
for mask in range(64):
 built=nonassembly|{n for i,n in enumerate(assemblies) if mask>>i&1};G['built']=built
 pending=[n for n in order if n not in built]
 pcount=len([n for n in pending if n in assemblies]);forecast=240*pcount+300+sum(2*costs[G['classify'](n)] for n in pending if n not in assemblies)
 for delta in [-1,0,1]:
  G['deadline']=1000+forecast+delta;G['route']={};stopped=False
  try:G['reserve']()
  except G['Stop'] as e:assert e.kind=='L_RESOURCE';stopped=True
  assert stopped==(delta<0);r=json.loads((ev/'routing.json').read_text());assert r['remaining_assembly_modules']==pcount and r['assembly_reserve_seconds']==240*pcount and r['planning_seconds']==forecast and r['remaining_modules']==len(pending) and r['planning_class_costs']==costs
  records.append([mask,delta,forecast,pcount,stopped])
G['built']=set(order);G['route']={};G['deadline']=1300;G['reserve']();assert G['route']['planning_seconds']==300 and G['route']['remaining_modules']==0
record={'modules':len(order),'audits':sum(bool(x) for x in manifest.values()),'declarations':sum(map(len,manifest.values())),'generated_source_digest':hashlib.sha256(b''.join(n.encode()+b'\0'+files[n].read_bytes() for n in sorted(order))).hexdigest(),'fixture_sha256':hashlib.sha256((root/'fixture.json').read_bytes()).hexdigest(),'manifest_blob':blob(raw),'internal_edges':sum(d in files for ds in imports.values() for d in ds),'external_imports':external,'numeric_counts':counts,'table_entries':len(zz),'table_transitions':len(zz)-1,'table_digest':hashlib.sha256(gen.packed(zz)).hexdigest(),'table_last':zz[-1],'contrast_selected':len(fixture['contrast_selected']),'mutation_controls_external':len(mutations),'pilot_closure':len(basebuilt),'pending_assemblies_postpilot':len(set(assemblies)-basebuilt),'reserve_boundary_tests':len(records),'completed_inventory_boundary':True,'records':records}
(root/'PFA_RESULT.json').write_text(json.dumps(record,indent=2)+'\n');print(json.dumps({k:v for k,v in record.items() if k!='records'},indent=2));print('receipt SHA256',hashlib.sha256((root/'PFA_RESULT.json').read_bytes()).hexdigest())
