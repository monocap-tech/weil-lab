"""Bank 27 metadata-only repin and bounded next-range receipt. No numerical changes."""
import hashlib, json, sys, zipfile, subprocess
from fractions import Fraction as F
from pathlib import Path
root=Path(__file__).resolve().parent
custody=root/"coarse_cache_custody"
arrays=root/"core_chunk_arrays"
pins={
 "core_chunk_summary.json":"184d7b8dcf7e0f5b0ecb3b2ec784bf6ff80b14fb",
 "coarse_cache_custody/recovery_manifest.json":"fde1950a8dc19fa1424cc649096baaadce66a025",
 "core_vector.py":"0f784c9e1145408d66ffb290b1804fc82f3382fc",
 "core_vector_batch.py":"30a2ceb0d0e546c9316023b07e34642285da9fd2",
 "core_vector_range_verify.py":"baac142d6a6416efae4e126f3c1668b2ce9f865b",
 "core_vector_batch_92_156_summary.json":"d7c153053e9560a4793952a5ef822a1384a8affc",
}
def require(ok,msg):
 if not ok: raise RuntimeError(msg)
def sha(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def pin(n):
 b=(root/n).read_bytes()
 require(blob(b)==pins[n],n)
 return b
def dump(o): return (json.dumps(o,sort_keys=True,separators=(",",":"))+"\n").encode()
def once(s,a,b):
 require(s.count(a)==1,"transform anchor "+a)
 return s.replace(a,b,1)
def write_or_check(n,b,mode):
 p=root/n
 if mode=="verify" or p.exists(): require(p.read_bytes()==b,"readback "+n)
 else: p.write_bytes(b)
def repin(mode):
 require(sys.flags.optimize==0,"assertions disabled")
 for n in pins: pin(n)
 old=json.loads(pin("core_chunk_summary.json"))
 recovered=json.loads(pin("coarse_cache_custody/recovery_manifest.json"))
 prior=json.loads(pin("core_vector_batch_92_156_summary.json"))
 require(recovered["status"]=="PASS_45_HISTORICAL_PACKED_ARRAYS" and recovered["original_summary_blob"]==pins["core_chunk_summary.json"],"recovery seal")
 require(recovered["cases"]==15 and recovered["arrays"]==45 and recovered["raw_bytes"]==471859200,"cache coverage")
 require(prior["range"]==[92,156] and prior["cumulative_coarse"]==157 and prior["remaining_coarse"]==3940 and prior["remaining_refined"]==4097,"prior cursor")
 require(recovered["next_coarse_j"]==156 and recovered["retained_certified_fibers"]==157,"seal cursor")
 require(len(old["manifest"])==len(recovered["archives"])==15,"manifest length")
 arrays.mkdir(exist_ok=True)
 new=[]; records=[]
 for (clip,oldhash,entries),a in zip(old["manifest"],recovered["archives"]):
  require(a["clip"]==clip and a["historical_metadata_sha256"]==oldhash and a["arrays"]==entries,"manifest identity")
  require(a["file"]==f"clip_{clip}.zip","archive name")
  raw=(custody/a["file"]).read_bytes()
  require(len(raw)==a["bytes"] and sha(raw)==a["sha256"],"archive "+str(clip))
  with zipfile.ZipFile(custody/a["file"]) as z:
   expected={e["file"] for e in entries}|{f"{clip}.json"}
   require(len(z.namelist())==len(expected) and set(z.namelist())==expected,"members")
   m=z.read(f"{clip}.json")
   require(m==dump({"name":"coarse","clip":clip,"coordinate_bytes":20,"length":262144,"transforms":entries}),"canonical metadata")
   (arrays/f"{clip}.json").write_bytes(m)
   for e in entries:
    b=z.read(e["file"])
    require(len(b)==e["bytes"]==10485760 and sha(b)==e["packed_sha256"],e["file"])
    (arrays/e["file"]).write_bytes(b)
  new.append([clip,sha(m),entries])
  records.append({"clip":clip,"old_metadata_sha256":oldhash,"new_metadata_sha256":sha(m),"archive_sha256":a["sha256"]})
 require(sum(len(x[2]) for x in new)==45,"array count")
 amended=dict(old,manifest=new)
 require({k:v for k,v in amended.items() if k!="manifest"}=={k:v for k,v in old.items() if k!="manifest"},"nonmanifest preservation")
 summary=dump(amended)
 v=once(pin("core_vector.py").decode(),"pin('core_chunk_summary.json','184d7b8dcf7e0f5b0ecb3b2ec784bf6ff80b14fb')","pin('core_chunk_summary_repin.json','"+blob(summary)+"')").encode()
 batch=pin("core_vector_batch.py").decode()
 batch=once(batch,"root/'core_vector.py'","root/'core_vector_repin.py'")
 batch=once(batch,pins["core_vector.py"],blob(v))
 batch=once(batch,"import core_vector as cv","import core_vector_repin as cv").encode()
 compile(v,"core_vector_repin.py","exec");compile(batch,"core_vector_batch_repin.py","exec")
 receipt={"status":"PASS_METADATA_ONLY_REPIN","custody_head":"6b09f60285ab4c86d58be905838a3dc118667e8b","historical_pins":pins,"repinned_summary_blob":blob(summary),"repinned_receiver_blob":blob(v),"repinned_batch_blob":blob(batch),"metadata":records,"array_count":45,"prior_coarse":157,"next_coarse_j":156,"freeze":{"M":32,"BP":"487/200","theta":"2/5","Q":8192,"K":256,"Kouter":2048},"holds":["COMPLETE_CORE","REFINED","COUPLED_SHELL","INFINITE_TAIL","CONTINUUM_SIGN","WHOLE_BANK_PSD","PROPOSITION_PROMOTION"]}
 for n,b in [("core_chunk_summary_repin.json",summary),("core_vector_repin.py",v),("core_vector_batch_repin.py",batch),("core_cache_repin_receipt.json",dump(receipt))]:write_or_check(n,b,mode)
 print("PASS_METADATA_ONLY_REPIN",flush=True)
def I(x):return tuple(F(int(n),int(d)) for n,d in x)
def pair(x):return [str(x.numerator),str(x.denominator)]
def summarize():
 pin("core_vector_range_verify.py")
 records=[]; weighted={k:[F(0),F(0)] for k in ("E","R","margin")}
 files={}
 for a in range(156,220,16):
  b=a+16
  names=[f"core_vector_{a}_{b}.json",f"core_vector_rows_{a}_{b}.zip",f"core_vector_verified_{a}_{b}.json"]
  r=json.loads((root/names[0]).read_bytes());v=json.loads((root/names[2]).read_bytes())
  require(r["js"]==list(range(a,b)) and [x["j"] for x in r["aggregate"]]==r["js"] and v["range"]==[a,b],"range")
  require(v["platform_checks"]=="PASS" and v["rows"]==16*513 and v["offbase_checks"]==16*512 and v["positive_denominators"]==16 and v["exact_interval_containment_checks"]==16*520,"counts")
  require(v["receipt_sha256"]==sha((root/names[0]).read_bytes()) and v["archive_sha256"]==r["archive_sha256"]==sha((root/names[1]).read_bytes()),"evidence")
  require(F(*map(int,v["min_D_lower"]))>0 and F(*map(int,v["min_delta_lower"]))>0,"positivity")
  for item in r["aggregate"]:
   for k in weighted:
    for i,x in enumerate(I(item[k])):weighted[k][i]+=x*F(2*3325,8192*11)
  for n in names:files[n]=sha((root/n).read_bytes())
  records.append(v)
 width=weighted["margin"][1]-weighted["margin"][0]
 require(width==sum((F(*map(int,r["weighted_margin_width"])) for r in records),F(0)),"width")
 out={"status":"PASS_COARSE_RANGE_156_220","range":[156,220],"previous_coarse":157,"cumulative_coarse":221,"remaining_coarse":3876,"remaining_refined":4097,"next_coarse_j":220,"rows":sum(x["rows"] for x in records),"checks":sum(x["exact_interval_containment_checks"] for x in records),"offbase":sum(x["offbase_checks"] for x in records),"positive_denominators":sum(x["positive_denominators"] for x in records),"min_D_lower":pair(min(F(*map(int,x["min_D_lower"])) for x in records)),"min_delta_lower":pair(min(F(*map(int,x["min_delta_lower"])) for x in records)),"weighted_sums":{k:[pair(x) for x in val] for k,val in weighted.items()},"weighted_margin_width":pair(width),"verification":records,"files":files,"repin_receipt_sha256":sha((root/"core_cache_repin_receipt.json").read_bytes()),"holds":["COMPLETE_CORE","REFINED","COUPLED_SHELL","INFINITE_TAIL","CONTINUUM_SIGN","WHOLE_BANK_PSD","PROPOSITION_PROMOTION"]}
 write_or_check("core_vector_batch_156_220_summary.json",dump(out),"create")
 print(out["status"],flush=True)
if __name__=="__main__":
 require(len(sys.argv)==2,"mode")
 if sys.argv[1] in ("repin","verify"):repin(sys.argv[1])
 elif sys.argv[1]=="summarize":summarize()
 else:raise RuntimeError("mode")
