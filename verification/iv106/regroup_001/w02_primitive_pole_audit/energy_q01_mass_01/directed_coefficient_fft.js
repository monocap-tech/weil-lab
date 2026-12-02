// Q01 fixed-point coefficient FFT; pilot-only acceptance, no energy sum.
'use strict';
const {execFileSync}=require('child_process'), crypto=require('crypto');
const hash=(b,alg='sha256')=>crypto.createHash(alg).update(b).digest('hex');
function blob(sha){
 let b;
 try {b=execFileSync('git',['cat-file','blob',sha],{maxBuffer:20e6,stdio:['ignore','pipe','ignore']});}
 catch(e){b=Buffer.from(execFileSync('gh',['api','repos/'+process.env.GITHUB_REPOSITORY+'/git/blobs/'+sha,'--jq','.content'],{maxBuffer:20e6}).toString().replace(/\s/g,''),'base64');}
 if(hash(Buffer.concat([Buffer.from('blob '+b.length+'\0'),b]),'sha1')!==sha)throw Error('blob '+sha);
 return b;
}
const gamma=blob('3ba0c4c3f6e333198ded1177102cef4518b9efd3').toString();
const sym=blob('3401a9f37e4db93d1f5dd54212369d4f8ee297c0').toString();
const i=sym.indexOf(' function isqrt('),j=sym.indexOf(' function expneg()',i);
if(i<0||j<0)throw Error('source anchor');
const b=new Function(gamma.split('if(typeof module')[0]+'\nconst abs=x=>x<0n?-x:x;const one=rat(1n);\n'+sym.slice(i,j).replace('max(abs(x[0]),abs(x[1]))','max([abs(x[0]),abs(x[1])])')+'\nreturn {P,fl,ce,rat,add,sub,neg,mul,div,sq,pi,phase,cmul,isqrt};')();
const {P,fl,ce,rat,add,sub,neg,mul,div,sq,pi,phase,cmul,isqrt}=b;
const zero=rat(0n),one=rat(1n),abs=x=>x<0n?-x:x,max=(a,b)=>a>b?a:b,mid=a=>fl(a[0]+a[1],2n),rad=(a,c)=>max(a[1]-c,c-a[0]);
const cs=(a,b)=>[sub(a[0],b[0]),sub(a[1],b[1])],ca=(a,b)=>[add(a[0],b[0]),add(a[1],b[1])],sc=(a,b)=>[mul(a[0],b),mul(a[1],b)];
const divide=(a,b)=>b[1]<0n?div(neg(a),neg(b)):div(a,b);
const cm=(a,b)=>[fl(a[0]*b[0]-a[1]*b[1],P),fl(a[0]*b[1]+a[1]*b[0],P)];
const den=1n<<1074n;
function read(sha,rawSha){
 const text=blob(sha).toString().replace(/\s/g,'');
 if(!/^[A-Za-z0-9+/]*={0,2}$/.test(text)||text.length%4)throw Error('base64');
 const raw=Buffer.from(text,'base64');
 if(raw.toString('base64')!==text||hash(raw)!==rawSha||raw.length%8)throw Error('raw hash');
 const x=[];
 for(let i=0;i<raw.length;i+=8){
   const bits=raw.readBigUInt64LE(i),e=Number((bits>>52n)&2047n),m=bits&((1n<<52n)-1n);
   if(e===2047)throw Error('nonfinite');
   const n=e===0?m:(m+(1n<<52n))<<BigInt(e-1);
   x.push(bits>>63n?-n:n);
 }
 return x;
}
const entries=[
 ['coarse','297fba324d16560980e7224249d94868313afba3','74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797','970de7940eeead9abbcedbd97dce632495f782d9','56ffeea6bfc18e76e58c52f6c2c68495d5f70898225b16e04c75530b932a3246'],
 ['refined','0f03d1d21a2def4c987c981a27f479876015bc40','e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3','effe9a7df9ea4ba09226494231a8a0dfc29b2227','dbdd5aaafe1cbd51a3082edd3dd115e411fa086aa1eea4172832864fb58a0ae0']
];
function twiddles(N){
 const root=phase(rat(-1n,BigInt(N))),w=root.map(mid),d=rad(root[0],w[0])+rad(root[1],w[1]);
 const z=[[P,0n]];let e=0n;
 for(let j=1;j<N/2;j++){z.push(cm(z[j-1],w));e+=ce(d*e,P)+d+2n;}
 return {z,T:e,d};
}
function fft(seq,N,tw){
 if(seq.length>N||(N&(N-1)))throw Error('FFT shape');
 const a=Array.from({length:N},()=>[0n,0n]);let E=0n;
 for(let j=0;j<seq.length;j++){const u=rat(seq[j],den),c=mid(u);a[j]=[c,0n];E=max(E,rad(u,c));}
 for(let i=1,j=0;i<N;i++){let bit=N>>1;for(;j&bit;bit>>=1)j^=bit;j^=bit;if(i<j)[a[i],a[j]]=[a[j],a[i]];}
 const stages=[];
 for(let m=2;m<=N;m*=2){
   let B=0n;for(const v of a)B=max(B,abs(v[0])+abs(v[1]));
   E=2n*E+ce(tw.T*(B+E),P)+2n;
   for(let i=0;i<N;i+=m)for(let j=0;j<m/2;j++){
     const x=a[i+j],y=cm(a[i+j+m/2],tw.z[j*N/m]);
     a[i+j]=[x[0]+y[0],x[1]+y[1]];a[i+j+m/2]=[x[0]-y[0],x[1]-y[1]];
   }
   stages.push(String(E));
 }
 const h=crypto.createHash('sha256');for(const v of a)h.update(v[0]+','+v[1]+'\n');
 return {a,E,receipt:{N,rootRadius:String(tw.d),twiddleRadius:String(tw.T),radius:String(E),stages,centreSha256:h.digest('hex')}};
}
function sample(f,k){const n=f.a.length,j=Number((k%BigInt(n)+BigInt(n))%BigInt(n));return f.a[j].map(c=>[c-f.E,c+f.E]);}
function J(k,N){if(k===0n)return one;if(k%N===0n)return zero;return divide(phase(rat(k,2n*N))[1],mul(pi,rat(k,N)));}
function Jp(k,N){if(k===0n)return zero;const v=rat(k,N),[c,s]=phase(rat(k,2n*N));return sub(divide(c,v),div(s,mul(pi,sq(v))));}
const l=isqrt(11n*P*P/3325n),sqrtH=[l,l+1n];
if(!(l*l*3325n<=11n*P*P&&(l+1n)**2n*3325n>11n*P*P))throw Error('sqrt');
function reconstruct(f,k){
 const N=8192n,M=N*32n,DF=f.slice(0,4).map(x=>sample(x,k)),Dq=sample(f[4],k);
 const a=J(k,N),bb=mul(rat(1n,2n),add(J(k-N,N),J(k+N,N))),cc=mul(rat(1n,2n),sub(J(k-N,N),J(k+N,N))),dd=div(Jp(k,N),pi);
 return sc(cs(cmul(phase(rat(-k,2n*N)),ca(ca(sc(DF[0],a),sc(DF[1],bb)),ca(sc([DF[2][1],neg(DF[2][0])],cc),sc([neg(DF[3][1]),DF[3][0]],dd)))),sc(cmul(phase(rat(-k,2n*M)),Dq),mul(rat(1n,32n),J(k,M)))),sqrtH);
}
const prior=blob('b1044be3ed62d62ba8c21df699731c724a2e9745').toString().split('\n').filter(x=>/^(coarse|refined),-?\d+,/.test(x)).map(x=>{const [name,k,...a]=x.split(',');return {name,k:BigInt(k),Z:[a.slice(0,2).map(BigInt),a.slice(2).map(BigInt)]};});
if(prior.length!==18)throw Error('pilot coverage');
const twN=twiddles(8192),twM=twiddles(262144),out=[];
for(const [name,qpin,qs,zpin,zs] of entries){
 const q=read(qpin,qs),z=read(zpin,zs);
 if(q.length!==665*31||z.length!==2660)throw Error('shape');
 const Q=[];
 for(let i=0;i<665;i++){const a=q.slice(i*31,(i+1)*31);a.push(-a.reduce((x,y)=>x+y,0n));if(a.reduce((x,y)=>x+y,0n)!==0n)throw Error('neutral');Q.push(...a);}
 const f=Array.from({length:4},(_,i)=>fft(z.slice(i*665,(i+1)*665),8192,twN));
 f.push(fft(Q,262144,twM));
 const rows=prior.filter(r=>r.name===name).map(r=>{
   const Z=reconstruct(f,r.k),overlap=Z.every((x,j)=>x[0]<=r.Z[j][1]&&r.Z[j][0]<=x[1]);
   if(!overlap)throw Error('pilot mismatch '+name+' '+r.k);
   return {k:String(r.k),Z:Z.map(x=>x.map(String)),width:Z.map(x=>String(x[1]-x[0])),overlap};
 });
 if(rows.length!==9)throw Error('coverage');
 out.push({name,rawHashes:[qs,zs],neutralCells:665,transforms:f.map(x=>x.receipt),rows});
}
console.log(JSON.stringify({status:'PASS_FULL_COEFFICIENT_FFT_PILOT',scale:String(P),witnesses:out,fullEnergyEvaluated:false,noPropositionPromotion:true},null,2));
