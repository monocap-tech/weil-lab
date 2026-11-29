// C27.04 directed real digamma, fixed-point interval arithmetic.
const P=10n**40n;
const fl=(a,b)=>a>=0n?a/b:-((-a+b-1n)/b),ce=(a,b)=>-fl(-a,b);
const rat=(a,b=1n)=>[fl(a*P,b),ce(a*P,b)];
const add=(a,b)=>[a[0]+b[0],a[1]+b[1]],neg=a=>[-a[1],-a[0]],sub=(a,b)=>add(a,neg(b));
const min=a=>a.reduce((x,y)=>x<y?x:y),max=a=>a.reduce((x,y)=>x>y?x:y);
function mul(a,b){const c=a.flatMap(x=>b.map(y=>x*y));return [fl(min(c),P),ce(max(c),P)]}
function div(a,b){if(b[0]<=0n)throw Error("positive denominator");return [min(a.flatMap(x=>b.map(y=>fl(x*P,y)))),max(a.flatMap(x=>b.map(y=>ce(x*P,y))))]}
const sq=a=>a[0]>=0n?mul(a,a):a[1]<=0n?mul(neg(a),neg(a)):[0n,ce(max([a[0]**2n,a[1]**2n]),P)];
function atan(n){let l=0n,h=0n;for(let k=0;k<64;k++){const j=BigInt(2*k+1),d=j*n**j;const v=rat(1n,d);if(k%2===0){l+=v[0];h+=v[1]}else{l-=v[1];h-=v[0]}}return [l,h+ce(P,129n*n**129n)]}
const pi=sub(mul(rat(16n),atan(5n)),mul(rat(4n),atan(239n)));
function logunit(x){ // exact fixed-point x in [1,2]
 if(x<P||x>2n*P)throw Error("range");
 const t=div([x-P,x-P],[x+P,x+P]),t2=mul(t,t);let q=t,s=[0n,0n];
 for(let j=1n;j<=127n;j+=2n){s=add(s,div(q,rat(j)));q=mul(q,t2)}
 const rem=div(q,mul(rat(129n),sub(rat(1n),t2)));
 return [2n*s[0],2n*(s[1]+rem[1])];
}
const ln2=logunit(2n*P);
function logpoint(x){if(x<=0n)throw Error("log");let l=x,h=x,k=0n;while(l>=2n*P){l=fl(l,2n);h=ce(h,2n);k++}while(l<P){l*=2n;h*=2n;k--}if(h>2n*P)throw Error("round boundary");return add([logunit(l)[0],logunit(h)[1]],mul(rat(k),ln2))}
const log=a=>[logpoint(a[0])[0],logpoint(a[1])[1]];
function cmul(a,b){return [sub(mul(a[0],b[0]),mul(a[1],b[1])),add(mul(a[0],b[1]),mul(a[1],b[0]))]}
const A=rat(129n,4n),error=rat(691n*4n**12n,2730n*12n*129n**12n);
function gamma(num,den){ // xi=num/den; even symbol
 const y=mul(pi,rat(num<0n?-num:num,den)),y2=sq(y),norm=add(sq(A),y2);
 let out=sub(mul(rat(1n,2n),log(norm)),log(pi));
 const inv=[div(A,norm),neg(div(y,norm))];
 out=sub(out,mul(rat(1n,2n),inv[0]));
 const inv2=cmul(inv,inv);let pow=inv2;
 for(const [b,d] of [[1n,12n],[-1n,120n],[1n,252n],[-1n,240n],[1n,132n],[-691n,32760n]]){out=sub(out,mul(rat(b,d),pow[0]));pow=cmul(pow,inv2)}
 for(let j=0n;j<32n;j++){const a=rat(4n*j+1n,4n);out=sub(out,div(a,add(sq(a),y2)))}
 return [out[0]-error[1],out[1]+error[1]];
}
function verify(){let rows=[],width=0n;for(const n of [0n,1n,2n,16n,128n,1024n,4096n,8192n,8192n*256n,8192n*2048n+4096n]){const a=gamma(n*3325n,8192n*11n);if(a[1]-a[0]>width)width=a[1]-a[0];rows.push([String(n),...a.map(String)])}return {scale:String(P),error:error.map(String),rows,max_test_width:String(width)}}
if(typeof module!=="undefined"){module.exports={gamma,verify};if(require.main===module)console.log(JSON.stringify(verify()));}
