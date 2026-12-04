import hashlib,zipfile,re,sys,time,json
from pathlib import Path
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
 bound=max(sum(map(abs,x)) for x in X)*max(abs(y) for col in Y for y in col)+max(abs(z) for row in Z for z in row)
 B=1<<bound.bit_length(); assert B>bound
 def pack(v,step=1): return sum(x*B**(j*step) for j,x in enumerate(v))
 t=time.perf_counter(); direct=[[sum(a*b for a,b in zip(x,y)) for y in Y] for x in X]; dt=time.perf_counter()-t
 assert direct==Z
 t=time.perf_counter(); lhs=sum(pack([x[k] for x in X],8)*pack([y[k] for y in Y]) for k in range(242)); rhs=pack([v for row in Z for v in row]); pt=time.perf_counter()-t
 assert lhs==rhs
 for j in range(32): assert lhs!=rhs+B**j
 result.append(dict(kind=label,coordinates=32,base_bits=B.bit_length(),direct_terms=7744,packed_terms=242,direct_seconds=dt,packed_seconds=pt,mutations_rejected=32))
print(json.dumps(result,indent=2))
