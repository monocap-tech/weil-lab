import hashlib,zipfile,re,sys,json
from pathlib import Path
sys.set_int_max_str_digits(0)
root=Path(sys.argv[1]); N=242
pins={14582437652:'258637da71e96468ed7c6ac5b0a4480ce06cdee9989aef8e71a4cd09059789e0',14644051272:'12bb99f055e9fe8843b33ca110877729114331b6e68361b98f8b449357ae3a55'}
def load(id,folder,prefixes):
 p=root/f'github-actions-artifact-{id}.zip'
 with p.open('rb') as f: assert hashlib.file_digest(f,'sha256').hexdigest()==pins[id]
 out={k:{} for k in prefixes}
 with zipfile.ZipFile(p) as z:
  files=[n for n in z.namelist() if re.fullmatch(r'WeilDefect/Generated/'+folder+r'/Rows\d+\.lean',n)]
  assert len(files)==61
  for n in files:
   s=z.read(n).decode()
   for k in prefixes:
    for m in re.finditer(r'def '+k+r'(\d{3}) : Array ℤ := #\[(.*?)\]',s,re.S):
     i=int(m[1]); assert i not in out[k]; out[k][i]=[int(v) for v in re.findall(r'\((-?\d+):ℤ\)',m[2])]
 for k,v in out.items():
  assert set(v)==set(range(N)); assert all(len(v[i])==(i+1 if 'Lower' in k else N) for i in v),k
 return [out[k] for k in prefixes]
D,L=load(14582437652,'NF702Inputs',['nf702D','nf702LowerH']);HD,A=load(14644051272,'NF703Cache',['nf703HD','nf703LowerA'])
H=[[L[max(i,j)][min(i,j)] for j in range(N)] for i in range(N)]
X=max(max(sum(map(abs,row)) for row in H),max(sum(abs(HD[k][i]) for k in range(N)) for i in range(N)))
M=max(abs(v) for row in D.values() for v in row); Z=max(abs(v) for mat in (HD,A) for row in mat.values() for v in row)
B=1<<(X*M+Z).bit_length(); assert X*M+Z<B
print(json.dumps(dict(dimensions=[N,N],D_entries=N*N,H_lower=N*(N+1)//2,HD_entries=N*N,A_lower=N*(N+1)//2,X_bits=X.bit_length(),M_bits=M.bit_length(),Z_bits=Z.bit_length(),B_bits=B.bit_length(),base_exponent=B.bit_length()-1)))
for i in range(2,6):
 for j in range(8,16):
  assert sum(H[i][k]*D[k][j] for k in range(N))==HD[i][j]
  assert sum(D[k][j]*HD[k][i] for k in range(N))==A[j][i]
print('64 pilot direct products PASS')
