// C27.05i triple prime: noninteger sampled response.
const fs=require('fs'),crypto=require('crypto');
const pins={
  "symbol_response.js": "3401a9f37e4db93d1f5dd54212369d4f8ee297c0",
  "gamma_intervals.js": "3ba0c4c3f6e333198ded1177102cef4518b9efd3",
  "noninteger_fourier.json": "a00f0ef56a8566c4fe27e77670df0c8b48403e1c",
  "moments_coarse_summary.jsonl": "d07a80cbff266af3293dcd1861132de796e59457",
  "moments_coarse_0.jsonl": "fa57a19d0d5348acbed821290b3ab8b7f4fd8261",
  "moments_coarse_16.jsonl": "425e729d1bd5a945d21a00a86d8d9baf02389728",
  "moments_coarse_32.jsonl": "bf06e1844b9d497843540c58c9307819f3a26bb8",
  "moments_coarse_48.jsonl": "74a25658525f8a236f7b66c14abe73a48bc63e76",
  "moments_refined_summary.jsonl": "ba2920eefe014c28296e78b88c71f36613b015cc",
  "moments_refined_0.jsonl": "6c05dff5feaec33f0afb729c186432e48560659e",
  "moments_refined_16.jsonl": "a00e0594a33fa40001b469b12780037ca375e67d",
  "moments_refined_32.jsonl": "c5f490dc5326780bc11ad3b3e2a097ba9b824ca4",
  "moments_refined_48.jsonl": "b8ca64879af8f16ffcd8121034cdaecb35ebd720"
};
const inputs={};for(const [name,sha] of Object.entries(pins)){const b=fs.readFileSync(name);if(crypto.createHash('sha1').update('blob '+b.length+'\0').update(b).digest('hex')!==sha)throw Error(name);inputs[name]=b.toString();}
function verify(inputs){
 const P=10n**40n,parse=n=>inputs[n].trim().split("\n").map(JSON.parse);
 const {rat,add,sub,neg,mul,div,sq,pi,log,gamma,cmul}=new Function(inputs["gamma_intervals.js"].split("if(typeof module")[0]+"\nreturn {rat,add,sub,neg,mul,div,sq,pi,log,gamma,cmul};")();
 const z=rat(0n),one=rat(1n),abs=x=>x<0n?-x:x,max=(a,b)=>a>b?a:b,fl=(a,b)=>a>=0n?a/b:-((-a+b-1n)/b),ce=(a,b)=>-fl(-a,b);
 const C=(a,b=z)=>[a,b],ca=(a,b)=>[add(a[0],b[0]),add(a[1],b[1])],cs=(a,b)=>[sub(a[0],b[0]),sub(a[1],b[1])],scale=(a,b)=>[mul(a[0],b),mul(a[1],b)];
 const inv=(a,b)=>{const d=add(sq(a),sq(b));return [div(a,d),neg(div(b,d))]};
 const fmt=a=>a.map(x=>Array.isArray(x)?x.map(String):String(x)),width=a=>a[1]-a[0],rectwidth=a=>max(width(a[0]),width(a[1]));
 function isqrt(n){let x=1n<<BigInt(Math.ceil(n.toString(2).length/2));while(true){const y=(x+n/x)>>1n;if(y>=x)return x;x=y}}
 const primes=[[2,2,490130],[3,3,634285],[4,2,346574],[5,5,719763],[7,7,735485],[8,2,245065],[9,3,366205]];
 const coeff=new Map(),logs=new Map();
 for(const [n,p,up] of primes){const s=isqrt(BigInt(n)*P*P);if(!(s*s<=BigInt(n)*P*P&&(s+1n)**2n>BigInt(n)*P*P))throw Error("sqrt");
 const a=div(log(rat(BigInt(p))),[s,s+1n]);if(a[0]<=0n||a[1]*1000000n>BigInt(up)*P)throw Error("E4 upper");coeff.set(n,a);logs.set(n,log(rat(BigInt(n))));}
 // Taylor on reduced turns. Reduce by a single exact integer, no discontinuity issue.
 function phase(turns){const m=fl(turns[0]+turns[1]+P,2n*P),t=sub(turns,rat(m)),x=mul(mul(rat(2n),pi),t);
 if(max(abs(x[0]),abs(x[1]))>4n*P)throw Error("phase range");
 const x2=sq(x);let ct=one,st=x,c=ct,s=st;
 for(let k=1n;k<32n;k++){ct=neg(div(mul(ct,x2),rat(2n*k*(2n*k-1n))));st=neg(div(mul(st,x2),rat(2n*k*(2n*k+1n))));c=add(c,ct);s=add(s,st);}
 let fact=1n;for(let k=1n;k<=65n;k++){fact*=k;if(k>=64n&&4n**k*P>=fact)throw Error("Taylor remainder");}
 return [[c[0]-1n,c[1]+1n],[s[0]-1n,s[1]+1n]];
 }
 function expneg(){let term=one,sum=one;for(let k=1n;k<48n;k++){term=neg(div(mul(term,rat(11n,20n)),rat(k)));sum=add(sum,term);}let fac=1n;for(let i=1n;i<=48n;i++)fac*=i;
 const rem=ce(P*11n**48n,20n**48n*fac);return [sum[0],sum[1]+rem];}
 const em=expneg(),ep=div(one,em),rows=[];
 for(const name of ["coarse","refined"]){
 const ms=[0,16,32,48].flatMap(i=>parse(`moments_${name}_${i}.jsonl`)),ps=parse(`moments_${name}_summary.jsonl`)[0];if(ms.length!==64)throw Error("moments");
 const pole=ps.pole_minus_plus.map(a=>a.map(BigInt));
 for(const r of JSON.parse(inputs["noninteger_fourier.json"]).rows.filter(r=>r.name===name)){
 const v=BigInt(r.j),Q=8192n,xi=rat(v*3325n,11n*Q),y=mul(mul(rat(2n),pi),xi),G=gamma(v*3325n,11n*Q),edge=phase(rat(-665n*v,Q));let prime=z,ex=C(z),ug=C(z),up=C(z);
 for(const [n] of primes){const ph=phase(mul(rat(-v*3325n,11n*Q),logs.get(n)));prime=add(prime,mul(mul(rat(2n),coeff.get(n)),ph[0]));}
 const S=sub(G,prime),D=sub(sub(sub(G,rat(1331n,165834375n)),rat(1461n,1000n)),mul(rat(2n,5n),prime));
 const Z=r.rows.find(x=>x.n===0).scaled.map(a=>a.map(BigInt));
 for(const x of r.rows.filter(x=>x.n!==0))ex=ca(ex,scale(x.scaled.map(a=>a.map(BigInt)),coeff.get(x.n)));
 // Noninteger right edge phase multiplies right exterior only.
 for(let j=0;j<64;j++){if(ms[j].rate!==`${4*j+1}/2`)throw Error("rate");
 const lambda=rat(BigInt(4*j+1),2n),[a,b]=ms[j].edge.map(x=>x.map(BigInt));ug=ca(ug,ca(cmul(edge,scale(inv(lambda,y),a)),scale(inv(lambda,neg(y)),b)));}
 // Pole s=+1/2 and -1/2; common phase removed, right edge phase retained.
 // use (exp(sa)-exp(-sa))/(s-y), with signed numerator and denominator.
 up=ca(scale(cmul(inv(rat(1n,2n),neg(y)),cs(scale(edge,ep),C(em))),pole[0]),scale(cmul(inv(rat(-1n,2n),neg(y)),cs(scale(edge,em),C(ep))),pole[1]));
 const U=ca(ca(ex,ug),up),V=ca(scale(Z,S),U),E=mul(S,add(sq(Z[0]),sq(Z[1])));
 if(abs(v)>Q/2n&&D[0]<=0n)throw Error("offbase D");if(width(G)>10n**21n)throw Error("gamma guard");
 rows.push({name,j:Number(v),edge:fmt(edge),gamma:fmt(G),prime:fmt(prime),S:fmt(S),D:fmt(D),Z:fmt(Z),exterior_prime:fmt(ex),exterior_gamma:fmt(ug),pole:fmt(up),U:fmt(U),V:fmt(V),energy:fmt(E),V_width:String(rectwidth(V))});
 }}
 // Conditional finite symbol perturbation: |delta S|, |delta D| <= 2e-19
 // ||Z||<=3, ||V||<=140 (proved analytically in report), V perturbed by <=6e-19.
 // A>=3/5, A' >= 1/2, resolvent norm <= (10/3)*||delta A||.
 const e=2n*10n**21n,ve=3n*e,V=140n*P;
 const energy=9n*e*P,resp=2n*(2n*V*ve+ve**2n),op=ce(10n*e*V**2n,3n*P),total=energy+resp+op;
 if(total*10n**13n>=P**2n)throw Error("budget");
 return {scale:String(P),coefficients:[...coeff].map(([n,a])=>[n,...fmt(a)]),rows,negative_frequencies_by_conjugation:true,symbol_guard:String(e),conditional_symbol_sensitivity:{energy:String(energy),response:String(resp),inverse:String(op),total:String(total),denominator:String(P**2n)}};
}

function checks(result){let count=0;for(const name of ["coarse","refined"]){const a=result.rows.find(x=>x.name===name&&x.j===1),b=result.rows.find(x=>x.name===name&&x.j===-1);for(const k of ["Z","exterior_prime","exterior_gamma","pole","U","V"]){for(let i=0;i<2;i++){let l=BigInt(b[k][i][0]),h=BigInt(b[k][i][1]);if(i===1)[l,h]=[-h,-l];if(BigInt(a[k][i][0])>h||BigInt(a[k][i][1])<l)throw Error("conjugation");count++;}}}return count;}
const result=verify(inputs);result.conjugate_coordinate_checks=checks(result);console.log(JSON.stringify(result));
