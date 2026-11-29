const fs=require('fs'),crypto=require('crypto');
const pins={
  "gamma_intervals.js": "3ba0c4c3f6e333198ded1177102cef4518b9efd3",
  "fourier_bounds.json": "62b525f46733dd3efb819d4c749d031b00e47cdc",
  "weighted_input.json": "1de4a95d1287f37319396505242648f22a42607f",
  "fft_coarse.jsonl": "e51313bc1aa1eea09ac5b8cc2f27c8c039431eb7",
  "fft_refined.jsonl": "ac6b6e8f14146304380b74c1b789c545e887308b",
  "phase_atoms_0.jsonl": "04f17f67fba46f5931ad5b58b2b522785452ac83",
  "phase_atoms_1.jsonl": "a7d026ab8c7d538dc6ecf4b83f79303d54a0c591",
  "phase_atoms_2.jsonl": "23a20d93d2d125e6b75909bcca030e33beb23c17",
  "phase_atoms_3.jsonl": "9079c38be28ab1f4a65a52854986f1553eee11e0",
  "phase_atoms_4.jsonl": "aa9ecc7da192533729388cbb4be511b02f710ba2",
  "phase_atoms_5.jsonl": "021dd584299e92380bb9d405703838d8964b662d",
  "phase_atoms_6.jsonl": "328c430590c5ba43505508647ffadf6a1642954d"
};
const inputs={};for(const [name,sha] of Object.entries(pins)){const b=fs.readFileSync(name);if(crypto.createHash('sha1').update('blob '+b.length+'\0').update(b).digest('hex')!==sha)throw Error(name);inputs[name]=b.toString();}
function verify(inputs){
 const P=10n**40n,Q=8192n,L=Q*32n,parse=n=>inputs[n].trim().split("\n").map(JSON.parse),fl=(a,b)=>b<0n?fl(-a,-b):a>=0n?a/b:-((-a+b-1n)/b);
 const {pi}=new Function(inputs["gamma_intervals.js"].split("if(typeof module")[0]+"\nreturn {pi};")();
 const dN=11n*P*Q,dD=6650n*fl(pi[0]+pi[1],2n);
 const B=JSON.parse(inputs["fourier_bounds.json"]),rmap=new Map(B.rows.map(r=>[r.key,r])),extra=BigInt(JSON.parse(inputs["weighted_input.json"]).extra_reconstruction_radius);
 const rows=[];
 function reconstruct(name,n,sign,j,clip,J){
 const v=BigInt(j),den=v*v*(v-Q)*(v+Q)*dD*dD,linear=dN*dD*v*(v-Q)*(v+Q),terms=[dN*dN*(v-Q)*(v+Q),dN*dN*v*(v+Q),dN*dN*v*(v-Q)];
 const c=[0,1].map(i=>fl(linear*(i===0?J[0][1]:-J[0][0])-terms.reduce((s,t,k)=>s+t*J[k+1][i],0n),den));
 const e=BigInt(rmap.get(`${name}/${clip}`).bands[0][1])+extra;
 return {n,sign,scaled:c.map(x=>[String(x-e),String(x+e)])};
 }
 const atoms=Array.from({length:7},(_,i)=>parse(`phase_atoms_${i}.jsonl`)).flat();
 for(const name of ["coarse","refined"]){
 const rr=parse(`fft_${name}.jsonl`).filter(x=>x.component);
 for(const j of [-1,1]){
 const idx=Number((BigInt(j)+L)%L),ni=(Number(L)-idx)%Number(L),get=(r,i)=>r.samples.find(x=>x[0]===i).slice(1).map(BigInt),p=get(rr[2],ni);
 const row=[reconstruct(name,0,0,j,0,[get(rr[0],idx),get(rr[1],idx),get(rr[2],idx),[p[0],-p[1]]])];
 for(const a of atoms.filter(x=>x.name===name)){const x=a.rows.find(x=>x.j===j&&x.k===0);row.push(reconstruct(name,a.n,a.sign,j,a.clip,x.components.map(z=>z.slice(0,2).map(BigInt))));}
 if(row.length!==15||new Set(row.map(r=>`${r.n}/${r.sign}`)).size!==15)throw Error("coverage");
 rows.push({name,j,rows:row});
 }}
 return {scale:String(P),rows};
}
console.log(JSON.stringify(verify(inputs)));
