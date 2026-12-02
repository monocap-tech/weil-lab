const {execFileSync}=require('child_process');
const crypto=require('crypto');
const pins={
  "gamma_intervals.js": "3ba0c4c3f6e333198ded1177102cef4518b9efd3",
  "symbol_response.js": "3401a9f37e4db93d1f5dd54212369d4f8ee297c0",
  "moments_coarse_summary.jsonl": "d07a80cbff266af3293dcd1861132de796e59457",
  "moments_refined_summary.jsonl": "ba2920eefe014c28296e78b88c71f36613b015cc"
};
const files={};
for(const [name,sha] of Object.entries(pins)){const b=execFileSync('git',['cat-file','blob',sha],{maxBuffer:10000000});if(crypto.createHash('sha1').update('blob '+b.length+'\0').update(b).digest('hex')!==sha)throw Error(name);files[name]=b.toString();}
function evaluate(files) {
 const sym=files["symbol_response.js"];
 const i=sym.indexOf(" function isqrt("),j=sym.indexOf(" function expneg()",i);
 if(i<0||j<0)throw Error("source anchor");
 const src=files["gamma_intervals.js"].split("if(typeof module")[0]+
 "\nconst abs=x=>x<0n?-x:x;\nconst one=rat(1n);\n"+
 sym.slice(i,j).replace("max(abs(x[0]),abs(x[1]))","max([abs(x[0]),abs(x[1])])")+
 "\nreturn {P,rat,add,sub,mul,div,gamma,phase,coeff,logs,primes};";
 const b=new Function(src)(),rows=[];
 for(const k of [0n,1n,-1n,8192n,-8192n,16384n,-16384n,55503n,-55503n]){
   const num=k*3325n,den=90112n;let pr=b.rat(0n);
   for(const [n] of b.primes)pr=b.add(pr,b.mul(b.mul(b.rat(2n),b.coeff.get(n)),b.phase(b.mul(b.rat(num,den),b.logs.get(n)))[0]));
   const g=b.gamma(num,den),s=b.sub(g,pr);
   if(s[1]-s[0]>10n**22n)throw Error("width");
   rows.push({k:String(k),G:g.map(String),P:pr.map(String),S:s.map(String),width:String(s[1]-s[0])});
 }
 for(const a of rows.filter(r=>BigInt(r.k)>0n)){
   const z=rows.find(r=>BigInt(r.k)===-BigInt(a.k));
   if(BigInt(a.S[0])>BigInt(z.S[1])||BigInt(z.S[0])>BigInt(a.S[1]))throw Error("symmetry overlap");
 }
 const poles=["coarse","refined"].map(name=>JSON.parse(files["moments_"+name+"_summary.jsonl"]));
 return {scale:String(b.P),rows,poles,full_energy_evaluated:false,no_proposition_promotion:true};
}
console.log(JSON.stringify(evaluate(files),null,2));
