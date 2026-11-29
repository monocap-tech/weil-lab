// C27.05i prime: run Node.js in bank_27; pinned inputs, exact rational centre kernel and finite weighted input-error bound.
const fs=require('fs'),crypto=require('crypto');
const pins={
  "fourier_bounds.json": "62b525f46733dd3efb819d4c749d031b00e47cdc",
  "dyadic.jsonl": "23fc2d6f30d37b2be3af1ac6852aab204cc14333",
  "gamma_intervals.js": "3ba0c4c3f6e333198ded1177102cef4518b9efd3",
  "moments_coarse_summary.jsonl": "d07a80cbff266af3293dcd1861132de796e59457",
  "moments_refined_summary.jsonl": "ba2920eefe014c28296e78b88c71f36613b015cc",
  "fft_coarse.jsonl": "e51313bc1aa1eea09ac5b8cc2f27c8c039431eb7",
  "fft_refined.jsonl": "ac6b6e8f14146304380b74c1b789c545e887308b",
  "phase_atoms_0.jsonl": "04f17f67fba46f5931ad5b58b2b522785452ac83",
  "resonance.jsonl": "1c005ea9d4d53a8a0b8adefce10fa8e72343fa4a"
};
const inputs={};for(const [name,sha] of Object.entries(pins)){const b=fs.readFileSync(name);if(crypto.createHash('sha1').update('blob '+b.length+'\0').update(b).digest('hex')!==sha)throw Error(name);inputs[name]=b.toString();}
function verify(inputs){
 const P=10n**40n,Q=8192n;
 const parse=n=>inputs[n].trim().split("\n").map(JSON.parse);
 const {rat,div,pi,gamma}=new Function(inputs["gamma_intervals.js"].split('if(typeof module')[0]+"\nreturn {rat,div,pi,gamma};")();
 const fl=(a,b)=>{if(b<0n)return fl(-a,-b);return a>=0n?a/b:-((-a+b-1n)/b)},ce=(a,b)=>-fl(-a,b),abs=x=>x<0n?-x:x,max=(a,b)=>a>b?a:b;
 const mid=a=>fl(a[0]+a[1],2n),rad=(a,c)=>max(c-a[0],a[1]-c),mag=a=>max(abs(a[0]),abs(a[1]));
 const pi0=mid(pi),f=div(rat(11n,6650n),pi),f0n=11n*P,f0d=6650n*pi0,f0=rat(f0n,f0d);
 if(max(abs(f[0]-f0[1]),abs(f[1]-f0[0]))>1000n||f[1]*19950n>11n*P||f0[1]*19950n>11n*P)throw Error("f approximation");
 const B=JSON.parse(inputs["fourier_bounds.json"]),keys=["near_0","near_1","regular_1p5_to_256p5","shell"],counts=[Q+1n,2n*(Q+1n),512n*Q+2n,4097n*Q+2n];
 let B0=0n,Bd=0n;
 for(const r of B.rows){const a=r.jump_abs_bound.map(BigInt),e=r.jump_radius.map(BigInt);B0=max(B0,a[0]+e[0]);Bd=max(Bd,a.slice(1).reduce((s,x,i)=>s+x+e[i+1],0n));}
 const extra=ce(1000n*Q*B0,P)+ce(1000n*22n*Q**2n*Bd,19950n*P)+2n;
 const l2num=(keys.reduce((s,k,i)=>s+counts[i]*(BigInt(B.maxima[k])+extra)**2n,0n)+3n*22526n**2n)*3325n,l2den=11n*Q*P**2n;
 if(l2num*10n**44n>=l2den)throw Error("Fourier L2");
 for(const r of parse("dyadic.jsonl")){const m=r.max_abs.map(BigInt);if(m[0]*2n>=3n*P||m[1]+2n*(m[2]+m[3])>=40n*P)throw Error("physical bound");}
 if(40n*11n*2n>=3325n*32n||Q*11n<=3325n*11n/5n)throw Error("physical geometry");
 const gl=gamma(0n,1n),gh=gamma(4097n*3325n,22n);
 if(gl[0]<=-20n*P||gh[1]>=20n*P)throw Error("gamma size");
 const cup=2n*[490130n,634285n,346574n,719763n,735485n,245065n,366205n].reduce((a,b)=>a+b,0n);
 if(cup>=8000000n||4097n*3325n>=11n*1200n**2n)throw Error("prime or measure");
 // |w|<2; each edge moment <=2/lambda. Exterior Fourier sum <= sum 4/lambda².
 let Mgamma=0n;for(let i=0n;i<64n;i++)Mgamma+=ce(16n*P,(1n+4n*i)**2n);
 const stats=[];
 for(const name of ["coarse","refined"]){
 const ps=parse(`moments_${name}_summary.jsonl`)[0];
 let M=Mgamma,Me=0n;
 // using full width as conservative centre radius
 for(let i=0n;i<64n;i++)Me+=ce(4n*BigInt(ps.max_edge_width),1n+4n*i);
 for(const x of ps.pole_minus_plus){const a=x.map(BigInt);M+=6n*mag(a);Me+=6n*rad(a,mid(a));}
 const V=108n*P+1200n*M,Ve=36n*10n**18n+1200n*Me;
 const Ze=10n**18n,energy=28n*(6n*P*Ze+Ze**2n),dual=ce(5n*(2n*V*Ve+Ve**2n),3n);
 const pole=ps.pole_plus_leading_image.map(BigInt),poleErr=rad(pole,mid(pole))*P,total=energy+dual+poleErr;
 if(total*10n**13n>=2n*P**2n)throw Error("allocation");
 stats.push({name,moment_pointwise_bound:String(M),moment_pointwise_radius:String(Me),Vnorm_upper:String(V),Verror_upper:String(Ve),energy_error_numerator:String(energy),dual_error_numerator:String(dual),pole_error_numerator:String(poleErr),total_error_numerator:String(total),error_denominator:String(P**2n)});
 }
 function reconstruct(jump,n){
   if(n===0n||abs(n)===Q)throw Error("resonance");
   const dN=f0n*Q,dD=f0d,den=n*n*(n-Q)*(n+Q)*dD*dD,linear=dN*dD*n*(n-Q)*(n+Q);
   const terms=[dN*dN*(n-Q)*(n+Q),dN*dN*n*(n+Q),dN*dN*n*(n-Q)];
   return [0,1].map(c=>fl(linear*(c===0?jump[0][1]:-jump[0][0])-terms.reduce((s,t,i)=>s+t*jump[i+1][c],0n),den));
 }
 const rmap=new Map(B.rows.map(r=>[r.key,r])),res=parse("resonance.jsonl"),samples=[];
 function sample(name,n,s,j,k,clip,jumps){
 const v=BigInt(j)+Q*BigInt(k),c=reconstruct(jumps,v),b=rmap.get(`${name}/${clip}`),band=abs(v)<=Q/2n?0:abs(v)<=3n*Q/2n?1:abs(v)<=513n*Q/2n?2:3,er=BigInt(b.bands[band][1])+extra;
 if(v===16n*Q){const y=res.find(y=>y.name===name&&y.v===16).rows.find(y=>y.n===n&&y.sign===s);for(let i=0;i<2;i++){const a=y.scaled[i].map(BigInt);if(c[i]+er<a[0]||c[i]-er>a[1])throw Error("intersection");}}
 samples.push({name,n,sign:s,j,k,centre:c.map(String),radius:String(er)});
 }
 for(const r of parse("phase_atoms_0.jsonl"))for(const x of r.rows){if(x.j===0&&x.k===0)continue;sample(r.name,r.n,r.sign,x.j,x.k,r.clip,x.components.map(a=>a.slice(0,2).map(BigInt)));}
 for(const name of ["coarse","refined"]){const rr=parse(`fft_${name}.jsonl`).filter(r=>r.component);
 for(const [j,k] of [[1,0],[-1,0],[0,16],[0,2048],[0,-2048]]){
 const n=BigInt(j)+Q*BigInt(k),L=Q*32n,i=Number((n%L+L)%L),ni=(Number(L)-i)%Number(L);
 const get=(r,idx)=>r.samples.find(x=>x[0]===idx).slice(1).map(BigInt),p=get(rr[2],ni);
 sample(name,0,0,j,k,0,[get(rr[0],i),get(rr[1],i),get(rr[2],i),[p[0],-p[1]]]);
 }}
 return {scale:String(P),pi_interval:pi.map(String),f_interval:f.map(String),extra_reconstruction_radius:String(extra),discrete_l2_squared:[String(l2num),String(l2den)],gamma_range:[String(gl[0]),String(gh[1])],stats,sample_count:samples.length,samples};
}
console.log(JSON.stringify(verify(inputs)));
