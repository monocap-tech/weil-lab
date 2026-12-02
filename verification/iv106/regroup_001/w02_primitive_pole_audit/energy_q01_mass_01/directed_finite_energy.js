// Q01 directed full signed finite lattice energy; external certificate, not native attachment.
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
const b=new Function(gamma.split('if(typeof module')[0]+'\nconst abs=x=>x<0n?-x:x;const one=rat(1n);\n'+sym.slice(i,j).replace('max(abs(x[0]),abs(x[1]))','max([abs(x[0]),abs(x[1])])')+'\nreturn {P,fl,ce,rat,add,sub,neg,mul,div,sq,pi,phase,cmul,isqrt,gamma,coeff,logs,primes};')();
const {P,fl,ce,rat,add,sub,neg,mul,div,sq,pi,phase,cmul,isqrt,coeff,logs,primes}=b;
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

// Recompute every signed index, no symmetry reduction. Reuse gamma/prime enclosures across witnesses.
const K=55503, L=rat(90112n,3325n),invL=rat(3325n,90112n);
const expected={
 coarse:['fe966f244bb5a882a87d6410e75ae400a42d09fea844c8affba4e5be910c7db2','c15fd7419a8a6f740291ad24b62d7a7e93467a1e9076ceb0d81a491ef3086d67','623288b64ab7d4ffd1cfa8b42c474f41cfe861754d21a1ac41e0440890d6e5dc','0b0bd58b02d833989e02cffd4c4db9e4557885da5fbebf2419e9f16eacb4675d','07c85e061a45bce934d598d97b7cddff3442150bd9b72725917d495a51be8412'],
 refined:['37d97923b7b6813e3d73b58e6745cc5ccd21cd9d494a8fc62c386ffa92ec07cd','0a682bf86fe2cac78f787b515eda998044f101c22e34f3b3a12608fbc8747780','576fb3bd54cdd470cb372177d46b4c2c862a64618c131ea2819b621e940c34d6','d7320cbcfdea20245df30cc7398ba46868788f82e99f59de88d8469731e30933','50599d81736ef22375e4edcdf40400016430706cea959ffdb8ebc2812d8758cf']
};
const polePins={coarse:'d07a80cbff266af3293dcd1861132de796e59457',refined:'ba2920eefe014c28296e78b88c71f36613b015cc'};
const fmt=a=>a.map(String),width=a=>a[1]-a[0];
const symbols=[];
let symbolMax=0n;
const symhash=crypto.createHash('sha256');
for(let k=-K;k<=K;k++){
 const num=BigInt(k)*3325n,den=90112n;let pr=zero;
 for(const [n] of primes)pr=add(pr,mul(mul(rat(2n),coeff.get(n)),phase(mul(rat(num,den),logs.get(n)))[0]));
 const S=sub(b.gamma(num,den),pr);
 if(width(S)>10n**22n)throw Error('symbol width '+k);
 symbolMax=max(symbolMax,width(S));symbols.push(S);
 symhash.update(k+','+S.join(',')+'\n');
}
const symbolDigest=symhash.digest('hex');
const energyRows=[];
function pole(name,qs,zs){
 const m=JSON.parse(blob(polePins[name]).toString());
 if(m.name!==name||m.scale!==String(P)||m.raw_hashes.join(',')!==[qs,zs].join(','))throw Error('pole identity');
 const q=m.pole_plus_leading_image.map(BigInt);
 if(q[0]>q[1])throw Error('pole order');
 return q;
}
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
 if(f.some((x,j)=>x.receipt.centreSha256!==expected[name][j]))throw Error('FFT digest mismatch '+name);
 let sum=zero,maxZ=0n,maxTerm=0n,coverage=0;
 const chunks=[],hashRows=crypto.createHash('sha256');
 let chunk=zero,start=-K;
 for(let k=-K;k<=K;k++){
   const Z=reconstruct(f,BigInt(k)),S=symbols[k+K];
   const W=add(sq(Z[0]),sq(Z[1]));
   const E=mul(invL,mul(W,S));
   if(Z.some(a=>a[0]>a[1])||W[0]<0n||E[0]>E[1])throw Error('interval order '+k);
   sum=add(sum,E);chunk=add(chunk,E);coverage++;
   maxZ=max(maxZ,max(width(Z[0]),width(Z[1])));maxTerm=max(maxTerm,width(E));
   hashRows.update([k,...Z[0],...Z[1],...S,...E].join(',')+'\n');
   if((k-start+1===1024)||k===K){chunks.push({start,end:k,count:k-start+1,energy:fmt(chunk)});start=k+1;chunk=zero;}
 }
 if(coverage!==2*K+1||chunks.reduce((n,c)=>n+c.count,0)!==coverage)throw Error('coverage');
 const p0=pole(name,qs,zs),base=add(sum,p0);
 const threshold=P/10n**25n;
 const massTotal=Q.reduce((v,q,j)=>{const i=Math.floor(j/32);return v+abs(z[i]-q)+abs(z[665+i])+abs(z[1330+i])+abs(z[1995+i]);},0n);
 const mass=rat(58n*massTotal,32000n*den);
 if(mass[1]*5n>22n*P)throw Error('mass');
 const verdict=base[0]>=threshold?'PASS_EXTERNAL_FIXED_WITNESS_BOUND':'HOLD_INSUFFICIENT_LOWER_BOUND';
 energyRows.push({name,coverage,rawHashes:[qs,zs],lattice:fmt(sum),pole:fmt(p0),base:fmt(base),threshold:String(threshold),massBound:fmt(mass),maxFourierWidth:String(maxZ),maxTermWidth:String(maxTerm),baseWidth:String(width(base)),rowSha256:hashRows.digest('hex'),chunks,verdict});
 out.push({name,rawHashes:[qs,zs],neutralCells:665,transforms:f.map(x=>x.receipt),rows});
}
console.log(JSON.stringify({status:energyRows.every(r=>r.verdict==='PASS_EXTERNAL_FIXED_WITNESS_BOUND')?'PASS_EXTERNAL_FINITE_ENERGY_BOTH':'HOLD_FINITE_ENERGY',scale:String(P),signedRange:[-K,K],symbolCount:symbols.length,symbolDigest,symbolMaxWidth:String(symbolMax),witnesses:out,energyRows,fullEnergyEvaluated:true,nativeAttachment:false,noUniversalPromotion:true},null,2));
