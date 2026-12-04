import hashlib,zipfile,re,sys,time,json,math
from pathlib import Path
from sympy import prevprime
sys.set_int_max_str_digits(0)
p=Path(sys.argv[1]); assert hashlib.sha256(p.read_bytes()).hexdigest()=='dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5'
with zipfile.ZipFile(p) as z:
 c=z.read('Common.lean').decode(); s=z.read('Block001.lean').decode()
def arr(s,n):
 a=re.search(r'def '+n+r'Data : Array ℤ := #\[(.*?)\]',s,re.S).group(1)
 return [int(x) for x in re.findall(r'-?\d+',a)]
Y=[arr(s,f'nf706Block001D{j}') for j in range(8)]
assert all(len(y)==242 for y in Y)
result=[]
for label,operand in [('HD','H'),('A','HD')]:
 X=[arr(c,f'nf706{operand}{i:03d}') for i in range(6,10)]
 Z=[arr(s,f'nf706Block001{label}{i:03d}Target') for i in range(6,10)]
 assert all(len(x)==242 for x in X) and all(len(z)==8 for z in Z)
 E=max(sum(map(abs,x)) for x in X)*max(abs(y) for col in Y for y in col)+max(abs(z) for row in Z for z in row)
 t=time.perf_counter(); direct=[[sum(a*b for a,b in zip(x,y)) for y in Y] for x in X]; dt=time.perf_counter()-t
 assert direct==Z
 for bits in (31,61,127):
  t=time.perf_counter(); mods=[]; M=1; q=1<<bits
  while M<=E:
   q=int(prevprime(q)); assert math.gcd(M,q)==1; M*=q; mods.append(q)
  prep=time.perf_counter()-t
  t=time.perf_counter(); checks=0
  for q in mods:
   xr=[[a%q for a in x] for x in X]; yr=[[b%q for b in y] for y in Y]
   for i,x in enumerate(xr):
    for j,y in enumerate(yr):
     assert (sum(a*b for a,b in zip(x,y))-Z[i][j])%q==0; checks+=1
  elapsed=time.perf_counter()-t
  # Two scalar negative controls, not 64 coordinate-level mutations.
  assert 1%mods[0]!=0 and mods[0]%mods[1]!=0
  result.append(dict(kind=label,bits=bits,error_bits=E.bit_length(),moduli=len(mods),product_bits=M.bit_length(),checks=checks,direct_seconds=dt,setup_seconds=prep,residue_seconds=elapsed,scalar_negative_controls=2))
print(json.dumps(result,indent=2))
