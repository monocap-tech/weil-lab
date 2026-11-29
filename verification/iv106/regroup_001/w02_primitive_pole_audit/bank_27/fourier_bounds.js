// C27.05i: run with Node.js in bank_27 directory; pins checked before calculation.
const fs=require('fs'),crypto=require('crypto');
const pins={
  "fft_coarse.jsonl": "e51313bc1aa1eea09ac5b8cc2f27c8c039431eb7",
  "fft_refined.jsonl": "ac6b6e8f14146304380b74c1b789c545e887308b",
  "fft_coarse_clip.jsonl": "f1f6b58d84826643381d8b1628c89f99a561d417",
  "fft_refined_clip.jsonl": "279a0166e9ba2efac0b5a270259268e713963156",
  "clip_coarse_0.jsonl": "24f76d9cdd783ebbe612aab455ee750451e31876",
  "clip_coarse_4.jsonl": "23bb5270e854927e5d3d6bfd7bf54d24aaead76d",
  "clip_coarse_8.jsonl": "c54813f22b250d817e60a28ba67b9e420fabf99d",
  "clip_coarse_12.jsonl": "1f84ef435193ccb6b83e37d92c3b292488757f00",
  "clip_refined_0.jsonl": "4de6129704c1aebe9b329d87e694f06fbe4f4f13",
  "clip_refined_4.jsonl": "9c7e60c2b100191420a33e36a7c700db7819dac4",
  "clip_refined_8.jsonl": "c4ba53e495cf88fb0771ca60ecd49deef1e87379",
  "clip_refined_12.jsonl": "688227bb45eeadf3457d2e3e4110c846c6aedee5",
  "clipping.jsonl": "3de19cb47e4a08a6d1fd50b4a7cba4d99e6d0a2d",
  "phase_summary.jsonl": "aa366d82c8919a2779e25e6a3bec2cfd58fdc87f",
  "resonance.jsonl": "1c005ea9d4d53a8a0b8adefce10fa8e72343fa4a"
};
const inputs={};for(const [name,sha] of Object.entries(pins)){const b=fs.readFileSync(name);if(crypto.createHash('sha1').update('blob '+b.length+'\0').update(b).digest('hex')!==sha)throw Error(name);inputs[name]=b.toString();}
function verify(inputs){
 const P=10n**40n,Q=8192n,T=655354n,ceil=(a,b)=>(a+b-1n)/b,abs=x=>x<0n?-x:x,max=(a,b)=>a>b?a:b,parse=n=>inputs[n].trim().split("\n").map(JSON.parse);
 const phases=new Map(parse("phase_summary.jsonl").filter(x=>x.status==="PHASE_TABLE").map(x=>[x.n,BigInt(x.combined_radius)]));
 const cases=new Map();for(const name of ["coarse","refined"]){
 for(const suff of ["","_clip"]){const rr=parse(`fft_${name}${suff}.jsonl`).filter(x=>x.component);if(rr.length!==3)throw Error("fft rows");cases.set(`${name}/${rr[0].clip}`,rr);}
 for(const j of [0,4,8,12])for(const r of parse(`clip_${name}_${j}.jsonl`)){const key=`${name}/${r.clip}`;if(cases.has(key))throw Error("duplicate");cases.set(key,r.transforms);}
 }
 if(cases.size!==30)throw Error("coverage");
 const aMap=new Map();for(const r of parse("clipping.jsonl"))for(const a of r.rows)aMap.set(`${r.name}/${a.sign*(a.subcell+1)}`,a);
 const rows=[];
 for(const [key,rr] of cases){
 const atom=aMap.get(key);if(!atom&&!key.endsWith("/0"))throw Error("missing atom");const F=atom?phases.get(atom.n):0n;
 const w=rr.map(r=>({B:BigInt(r.max_centre_l1),E:BigInt(r.radius)}));w.push(w[2]);
 const bounds=w.map(({B,E},i)=>{
 if(!atom)return [B+E,E];
 const indices=i<2?[i]:[2,3];let A=0n,D=0n;
 for(const k of indices){const [l,h]=atom.atom[k].map(BigInt),c=(l+h)>>1n;A+=abs(c);D+=max(c-l,h-c);}
 // exact unit phase: product centre error <= E+(B+E)*F/P+2, likewise atom.
 const err=E+ceil((B+E)*F,P)+2n+D+ceil((A+D)*T,P)+2n;
 return [B+E+A+D,err];
 });
 // fac=h/(2pi) < h/6, pointwise evaluate exact formula with exact rational denominators;
 // no arithmetic-rounding allowance for subsequent actual division: analytic disk input bound only.
 // Minimum nonzero |v|=1/Q; use stratification by disjoint integer |v| bands.
 const ef=(num,den)=>ceil(11n*num,19950n*den); // h/6
 const bands=[];
 for(const [label,lv,ld] of [["near_0",1n,Q/2n],["near_1",Q/2n,1n],["regular_1p5_to_256p5",3n*Q/2n,Q/2n],["shell",513n*Q/2n,511n*Q/2n]]){
 // bound all three derivative denominators by min(lv,ld).
 const m=lv<ld?lv:ld;
 const inner=bounds[0][1]+ef(Q*(bounds[1][1]+bounds[2][1]+bounds[3][1]),m);
 const e=ef(Q*inner,lv);
 bands.push([label,String(e)]);
 }
 rows.push({key,jump_radius:bounds.map(x=>String(x[1])),jump_abs_bound:bounds.map(x=>String(x[0])),bands});
 }
 const maxima={};for(const r of rows)for(const [k,v] of r.bands)maxima[k]=String(max(BigInt(maxima[k]||0),BigInt(v)));
 return {scale:String(P),cases:rows.length,rows,maxima};
}
console.log(JSON.stringify(verify(inputs)));
