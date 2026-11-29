// C27.05i triple prime: conservative fixed-point uniform width propagation; node guard checks.
const fs=require('fs'),crypto=require('crypto');
const pins={
  "gamma_intervals.js": "3ba0c4c3f6e333198ded1177102cef4518b9efd3",
  "symbol_response.json": "3991a2c0bc487afe7575252965a58e057f895089",
  "phase_summary.jsonl": "aa366d82c8919a2779e25e6a3bec2cfd58fdc87f"
};
const inputs={};for(const [name,sha] of Object.entries(pins)){const b=fs.readFileSync(name);if(crypto.createHash('sha1').update('blob '+b.length+'\0').update(b).digest('hex')!==sha)throw Error(name);inputs[name]=b.toString();}
function verify(inputs){
 const P=10n**40n,Q=8192n,ceil=(a,b)=>(a+b-1n)/b;
 const {pi,log,gamma,error,ln2}=new Function(inputs["gamma_intervals.js"].split("if(typeof module")[0]+"\nreturn {pi,log,gamma,error,ln2};")();
 const w=a=>a[1]-a[0],max=(a,b)=>a>b?a:b;
 // Width in fixed point units; outward scalar operations add <=2 units.
 if(pi[0]<=3n*P||pi[1]>=4n*P)throw Error("pi");
 // |xi|<10^6 and actual y=pi*xi < 3e6; verify sharper max and rounding allowance.
 const xmax=ceil(4097n*3325n*P,22n);
 if(xmax>=1000000n*P||ceil(pi[1]*xmax,P)>=3000000n*P)throw Error("domain");
 const wy=4n+1000000n*w(pi)+2n,wn=6000000n*wy+2n;
 if(wy>=P||wn>=P)throw Error("width precondition");
 // logunit(t): t in [0,1/3], t-width <=2; t^2 width <=4, endpoints t<1/2, t²<1/4.
 // q recurrence width <= ceil(wq/4+wt²/2)+2. Start <=2, induction <=16.
 if(ceil(16n,4n)+ceil(4n,2n)+2n>16n||3n**129n<=P)throw Error("log induction");
 // Remainder q upper <=17 units, denominator >=96; remainder upper <=1 unit (+1 conservative).
 if(129n*3n/4n<96n||ceil(17n,96n)>2n)throw Error("log remainder");
 const logunitWidth=2n*(64n*(16n+2n)+2n);
 if(w(ln2)>logunitWidth)throw Error("ln2");
 // x in [1, 10^14] for gamma logpoints (norm and pi). k<=50.
 if(2n**50n<=100000000000000n||3000000n**2n+33n**2n>=100000000000000n)throw Error("range reduction");
 const logpointWidth=52n*logunitWidth+2n;
 // For input interval [a,b] subset [1,10^14], true log variation <= width(a,b).
 const wlognorm=wn+2n*logpointWidth,wlogpi=w(pi)+2n*logpointWidth;
 // inv coordinate bound <1/16: y_hi<=y_lo+1, A>32. y_lo/(A²+y_lo²)<=1/(2A); extra <=1/1024.
 if(1n*P/64n+P/1024n+2n>=P/16n)throw Error("inv magnitude");
 const wi=ceil(wy,1024n)+ceil(wn,16n*1024n)+2n;
 // widths of complex product (all component endpoint abs <=1/16): <=ceil((u+v)/8)+4.
 const cw=(u,v)=>ceil(u+v,8n)+4n;
 if(2n*(P/16n)**2n/P+2n>=P/16n)throw Error("power magnitude");
 const wi2=cw(wi,wi);let wp=wi2,wt=ceil(wlognorm,2n)+2n+wlogpi+ceil(wi,2n)+2n;
 // coefficient magnitudes <1, interval width <=1. each product width <=wp+3.
 for(let j=0;j<6;j++){wt+=wp+3n;wp=cw(wp,wi2);}
 // each recurrence a/(a²+y²) has width <= a/(a²)^2 * wn+2 <=64 wn+2, a>=1/4 exact.
 wt+=32n*(64n*wn+2n)+2n*error[1];
 if(wt>=10n**21n)throw Error("gamma uniform guard");
 // Prime using authenticated phase disks and coefficient rectangle midpoint, one floor per product.
 const phaseRows=inputs["phase_summary.jsonl"].trim().split("\n").map(JSON.parse).filter(r=>r.status==="PHASE_TABLE");
 const coeff=JSON.parse(inputs["symbol_response.json"]).coefficients;
 let pe=0n;for(const [n,l,h] of coeff){const a=BigInt(l),b=BigInt(h),c=(a+b)/2n,e=max(c-a,b-c),d=BigInt(phaseRows.find(r=>r.n===n).combined_radius);
 if(a<0n||b>P)throw Error("coefficient");
 pe+=2n*(e+ceil((c+e)*d,P)+1n);}
 // gamma midpoint radius <= width; prime approximate real sum computed from fixed point phase centres.
 const se=wt+pe,de=wt+ceil(2n*pe,5n)+4n;
 if(se>=2n*10n**21n||de>=2n*10n**21n)throw Error("symbol target");
 // Guard execution on complete base-frequency half-grid and representative far aliases.
 let maxw=0n,checked=0;
 for(let j=0n;j<=Q/2n;j++){const a=gamma(j*3325n,Q*11n);if(w(a)>wt)throw Error("base width");maxw=max(maxw,w(a));checked++;}
 for(const k of [1n,16n,256n,257n,1024n,2048n])for(const j of [-4096n,-1n,0n,1n,4095n]){const a=gamma((k*Q+j)*3325n,Q*11n);if(w(a)>wt)throw Error("alias width");maxw=max(maxw,w(a));checked++;}
 return {scale:String(P),pi_width:String(w(pi)),y_width:String(wy),norm_width:String(wn),logunit_width:String(logunitWidth),logpoint_width:String(logpointWidth),inverse_width:String(wi),gamma_uniform_width:String(wt),prime_midpoint_radius:String(pe),S_radius:String(se),D_radius:String(de),guard_count:checked,max_observed_gamma_width:String(maxw)};
}
console.log(JSON.stringify(verify(inputs)));
