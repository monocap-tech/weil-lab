// Exploratory finite-band arithmetic screen, not a directed enclosure.
// Unit L2-normalized step basis; actual cardinal basis is divided by sqrt(h).
const N=665,h=11/3325,a=11/10,b0=-a+h/2,pi=Math.PI;
const powers=[[2,2],[3,3],[4,2],[5,5],[7,7],[8,2],[9,3]];
function gamma(x) {
  let y=pi*x,t=.25,s=0;
  while(t<12 && t*t+y*y<144){s-=t/(t*t+y*y);t++}
  let den=t*t+y*y,r=t/den,i=-y/den;
  let r2=r*r-i*i,i2=2*r*i,r4=r2*r2-i2*i2,i4=2*r2*i2,r6=r4*r2-i4*i2;
  return s+.5*Math.log(den)-r/2-r2/12+r4/120-r6/252-Math.log(pi);
}
function fft(re,im,inverse=false){
  const n=re.length;for(let i=1,j=0;i<n;i++){let b=n>>1;for(;j&b;b>>=1)j^=b;j^=b;if(i<j){[re[i],re[j]]=[re[j],re[i]];[im[i],im[j]]=[im[j],im[i]]}}
  for(let l=2;l<=n;l*=2){let ang=(inverse?2:-2)*pi/l;for(let j=0;j<l/2;j++){let cr=Math.cos(ang*j),ci=Math.sin(ang*j);for(let k=j;k<n;k+=l){let m=k+l/2,x=cr*re[m]-ci*im[m],y=cr*im[m]+ci*re[m];re[m]=re[k]-x;im[m]=im[k]-y;re[k]+=x;im[k]+=y}}}
  if(inverse)for(let i=0;i<n;i++){re[i]/=n;im[i]/=n}
}
function p(s,x){let t=2*pi*x, ep=Math.exp(s*a),em=1/ep,ct=Math.cos(t*a),st=Math.sin(t*a),r=(ep-em)*ct,i=-(ep+em)*st,den=s*s+t*t;return [(r*s-i*t)/den,(r*t+i*s)/den]}
function screen(Q,K){
 let names=["constant","cosine","odd_sine","alternating"], probes=names.map((name,k)=>{
  let c=Array.from({length:N},(_,j)=>{let x=b0+j*h;return k===0?1:k===1?Math.cos(pi*x/(2*a)):k===2?Math.sin(pi*x/a):(-1)**j});
  let norm=Math.sqrt(c.reduce((s,x)=>s+x*x,0));c=c.map(x=>x/norm);
  let moments=[-.5,.5].map(s=>c.reduce((sum,v,j)=>sum+v*Math.exp(s*(b0+j*h))*2*Math.sinh(s*h/2)/(s*Math.sqrt(h)),0));
  let re=new Float64Array(Q),im=new Float64Array(Q);re.set(c);fft(re,im);
  return {name,moments,re,im,dr:new Float64Array(Q),di:new Float64Array(Q),energy:0,raw:0,opt:0,corrected:0,mass:0};
 });
 function node(k,m){let u=k<Q/2?k/Q:k/Q-1,v=u+m,x=v/h,w=Math.log(Math.E+Math.abs(x)),S=gamma(x);for(let [n,p0] of powers)S-=2*Math.log(p0)/Math.sqrt(n)*Math.cos(2*pi*x*Math.log(n));let amp=Math.sqrt(h)*(v===0?1:Math.sin(pi*v)/(pi*v)),phase=-2*pi*x*b0;return {w,S,br:amp*Math.cos(phase),bi:amp*Math.sin(phase),pm:p(-.5,x),pp:p(.5,x)}}
 function value(q,k,t){let fr=t.br*q.re[k]-t.bi*q.im[k],fi=t.br*q.im[k]+t.bi*q.re[k];return [fr,fi,t.S*fr+q.moments[1]*t.pm[0]+q.moments[0]*t.pp[0],t.S*fi+q.moments[1]*t.pm[1]+q.moments[0]*t.pp[1]]}
 let dx=1/(Q*h);
 for(let k=0;k<Q;k++){
   let B=0,ar=probes.map(()=>0),ai=probes.map(()=>0),rr=probes.map(()=>0);
   for(let m=-K;m<=K;m++){
     let t=node(k,m);B+=(t.br*t.br+t.bi*t.bi)/t.w;
     for(let j=0;j<probes.length;j++){let q=probes[j],[fr,fi,vr,vi]=value(q,k,t);q.mass+=(fr*fr+fi*fi)*dx;q.energy+=t.S*(fr*fr+fi*fi)*dx;let raw=(vr*vr+vi*vi)/t.w;rr[j]+=raw;ar[j]+=(t.br*vr+t.bi*vi)/t.w;ai[j]+=(t.br*vi-t.bi*vr)/t.w}
   }
   for(let j=0;j<probes.length;j++){let q=probes[j];q.raw+=rr[j]*dx;q.opt+=(rr[j]-(ar[j]*ar[j]+ai[j]*ai[j])/B)*dx;q.dr[k]=ar[j]/B;q.di[k]=ai[j]/B}
 }
 for(let q of probes){fft(q.dr,q.di,true);let imMax=0;for(let k=0;k<Q;k++){let j=k<Q/2?k:k-Q;imMax=Math.max(imMax,Math.abs(q.di[k]));q.di[k]=0;if(j< -1024||j>=N+1024)q.dr[k]=0;}q.imaginaryCoefficientMax=imMax;fft(q.dr,q.di)}
 for(let k=0;k<Q;k++)for(let m=-K;m<=K;m++){let t=node(k,m);for(let q of probes){let [fr,fi,vr,vi]=value(q,k,t),er=vr-(t.br*q.dr[k]-t.bi*q.di[k]),ei=vi-(t.br*q.di[k]+t.bi*q.dr[k]);q.corrected+=(er*er+ei*ei)/t.w*dx}}
 return {Q,K,probes:probes.map(q=>{let E=q.energy+2*q.moments[0]*q.moments[1];return {name:q.name,finiteBandMass:q.mass,E,raw:q.raw,optimisticResidual:q.opt,finiteExteriorResidual:q.corrected,margin17:E-17*q.corrected,imaginaryCoefficientMax:q.imaginaryCoefficientMax}})};
}
const result={status:"FLOATING_FINITE_BAND_SCREEN_ONLY",N,h,exteriorCellsPerSide:1024,results:[screen(8192,32),screen(16384,64)]};

console.log(JSON.stringify(result,null,2));
