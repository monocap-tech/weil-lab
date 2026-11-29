"""Binary64 diagnostic via direct local Fourier integrals, not jump reconstruction."""
import core_fiber as c
import numpy as np,json
from scipy.special import digamma
h=float(c.h);a=1.1;Q=8192;N=665;M=32;u=1/Q;ks=np.arange(-256,257);v=u+ks;xi=v/h;y=2j*np.pi*xi
# independent profile integral formula for arbitrary local interval in parent units
# all v are nonintegers here.
def ints(v,l,r):
 def I(m):
  b=-2j*np.pi*m;return (np.exp(b*r)-np.exp(b*l))/b
 b=-2j*np.pi*v;Ir=2*(np.exp(b*r)*(r/b-1/b**2)-np.exp(b*l)*(l/b-1/b**2))
 return np.array([I(v),(I(v-1)+I(v+1))/2,(I(v-1)-I(v+1))/(2j),Ir])
a1,b1,c1,d1=c.ns['meta']['coarse'];q=c.ns['read'](c.ns['root']/'bank27'/'IV106_Bank24_coarse_M32.b64.txt',a1,b1);z=c.ns['read'](c.ns['root']/'bank17_inputs'/'IV106_Bank15_coarse_witness_transfer.txt',c1,d1)
q=np.array([float(x) for i in range(N) for x in q[i*31:(i+1)*31]+[-sum(q[i*31:(i+1)*31])]]);z=np.array(list(map(float,z))).reshape(4,N)
idx=(1+Q*ks)%Q;idxq=(1+Q*ks)%(Q*M)
# common phase removed: profile local parent-centre phase exp(-pi*i*v), step local center phase exp(-pi*i*v/M).
def full(lo,hi):
 # retained original parent whole-cell intervals; retained q full subcells; at most one partial for each.
 lo=max(lo,0.);hi=min(hi,float(N));assert lo<=hi
 whole=(np.arange(N)>=lo)&(np.arange(N)+1<=hi)
 ans=np.sqrt(h)*np.exp(-1j*np.pi*v)*np.sum(np.fft.fft(z*whole,n=Q,axis=1)[:,idx]*ints(v,-.5,.5),axis=0)
 for i in set((int(np.floor(lo)),int(np.floor(hi)))):
  if 0<=i<N and not whole[i]:
   l=max(lo-i,0)-.5;r=min(hi-i,1)-.5
   if l<r:ans+=np.sqrt(h)*np.exp(-2j*np.pi*v*(i+.5))*np.sum(z[:,i,None]*ints(v,l,r),axis=0)
 j=np.arange(N*M);wh=(j>=lo*M)&(j+1<=hi*M)
 ans-=np.sqrt(h)/M*np.exp(-1j*np.pi*v/M)*np.sinc(v/M)*np.fft.fft(q*wh,n=Q*M)[idxq]
 for i in set((int(np.floor(lo*M)),int(np.floor(hi*M)))):
  if 0<=i<N*M and not wh[i]:
   l=max(lo,i/M);r=min(hi,(i+1)/M)
   if l<r:ans-=np.sqrt(h)*q[i]*(np.exp(-2j*np.pi*v*r)-np.exp(-2j*np.pi*v*l))/(-2j*np.pi*v)
 return ans
Z=full(0,N);G=digamma(.25+1j*np.pi*xi).real-np.log(np.pi);S=G.copy();V=G*Z
for n,p in [(2,2),(3,3),(4,2),(5,5),(7,7),(8,2),(9,3)]:
 cc=np.log(p)/np.sqrt(n);s=np.log(n);S-=2*cc*np.cos(2*np.pi*xi*s)
 # inherited bank16 response: subtract supported translated interior, equivalently full prime symbol + exterior addback.
 for sg in [-1,1]:
  d=sg*s/h;V-=cc*np.exp(-2j*np.pi*v*d)*full(max(0,-d),min(N,N-d))
edge=np.exp(-2j*np.pi*v*N)
mid=lambda x:sum(map(int,x))/(2*c.P)
for j,m in enumerate(c.ms):
 mp,mm=map(mid,m['edge']);lam=.5+2*j;V+=mp*edge/(lam+y)+mm/(lam-y)
for s,mo in zip([.5,-.5],map(mid,c.pole)):V+=mo*(edge*np.exp(s*a)-np.exp(-s*a))/(s-y)
D=G-1331/165834375-1.461-.4*(G-S);off=ks!=0;g=u/v[off];b=V[off]-g*V[256];tau=np.sum(g*g/D[off]);C=np.sum(g*b/D[off]);delta=1+D[256]*tau;rank=D[256]*abs(C)**2/delta;R=np.sum(abs(b)**2/D[off])-rank;E=np.sum(S*abs(Z)**2)
r=json.load(open('core_fiber.json'));rows=[json.loads(x) for x in open('core_fiber_rows.jsonl')];get=lambda n:np.array([mid(x[n][0])+1j*mid(x[n][1]) for x in rows]);out=dict(aliases=len(rows),max_Z_discrepancy=float(np.max(abs(Z-get('Z')))),max_V_discrepancy=float(np.max(abs(V-get('V')))),delta=float(delta),E=float(E),R=float(R),rank=float(rank),delta_difference=float(abs(delta-mid(r['delta']))),E_difference=float(abs(E-mid(r['E']))),R_difference=float(abs(R-mid(r['R']))))
print(json.dumps(out))
