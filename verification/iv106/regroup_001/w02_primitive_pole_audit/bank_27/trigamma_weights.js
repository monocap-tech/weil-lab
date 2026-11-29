// C27.03 exact outward Euler-Maclaurin weights.
const P=10n**40n,Q=8192n,M=32n;
const ceil=(a,b)=>(a+b-1n)/b;
function half(t){
 const terms=[[1n,Q,M*t],[1n,Q**2n,2n*t**2n],[M,Q**3n,6n*t**3n],[-(M**3n),Q**5n,30n*t**5n],[M**5n,Q**7n,42n*t**7n]];
 let lo=0n,hi=0n;
 for(const [c,n,d] of terms){let a=P*(c<0n?-c:c)*n,l=a/d,h=ceil(a,d);if(c<0n){lo-=h;hi-=l}else{lo+=l;hi+=h}}
 const err=ceil(P*M**5n*Q**7n,42n*t**7n);return [lo-err,hi+err];
}
function weight(i,r,K){
 const kp=K+1n+(r-(K+1n)%M+M)%M;
 const kn=-K-1n-((-K-1n-r)%M+M)%M;
 const u=i===Q/2n?-i:i,p=u+Q*kp,n=-u-Q*kn;
 const a=half(p),b=half(n);
 return [a[0]+b[0],a[1]+b[1],P*Q**2n/p**2n+P*Q**2n/n**2n,ceil(P*Q**2n,p**2n)+ceil(P*Q**2n,n**2n)];
}
// Uniform width bounds and positivity over all |u|<=1/2, by monotonicity of each half-tail.
function verify(){
 const results=[];
 for(const K of [2048n,4096n,8192n,16384n,32768n]){
 let min=P,max=0n,width=0n,bandMin=P,bandWidth=0n;
 for(let r=0n;r<M;r++){
 const kp=K+1n+(r-(K+1n)%M+M)%M,kn=-K-1n-((-K-1n-r)%M+M)%M;
 const p=Q*kp,n=-Q*kn;
 const l=half(p+Q/2n)[0]+half(n+Q/2n)[0],h=half(p-Q/2n)[1]+half(n-Q/2n)[1];
 const w=20n+2n*ceil(P*M**5n*Q**7n,42n*(p-Q/2n)**7n)+2n*ceil(P*M**5n*Q**7n,42n*(n-Q/2n)**7n);
 if(l<=0n)throw Error("positive");if(l<min)min=l;if(h>max)max=h;if(w>width)width=w;
 if(K<32768n){const k2=2n*K,p2=Q*(k2+1n+(r-(k2+1n)%M+M)%M),n2=-Q*(-k2-1n-((-k2-1n-r)%M+M)%M);const bl=l-half(p2-Q/2n)[1]-half(n2-Q/2n)[1];if(bl<=0n)throw Error("band");if(bl<bandMin)bandMin=bl;const bw=w+20n+2n*ceil(P*M**5n*Q**7n,42n*(p2-Q/2n)**7n)+2n*ceil(P*M**5n*Q**7n,42n*(n2-Q/2n)**7n);if(bw>bandWidth)bandWidth=bw;}
 }
 results.push({K:Number(K),uniformLower:String(min),uniformUpper:String(max),pointwiseWidthBound:String(width),firstWeightWidthBound:"2",bandUniformLower:K<32768n?String(bandMin):null,bandPointwiseWidthBound:K<32768n?String(bandWidth):null});
 }
 return {scale:String(P),Q:Number(Q),M:Number(M),results};
}
if(typeof module!=="undefined"){module.exports={weight,verify};if(require.main===module)console.log(JSON.stringify(verify()));}
