"""Next bounded coarse range; pinned repin receiver and exact verifier unchanged."""
import hashlib,json,sys
from pathlib import Path
from fractions import Fraction as F
root=Path(__file__).resolve().parent
pins={
 "core_vector_range_verify.py":"baac142d6a6416efae4e126f3c1668b2ce9f865b",
 "core_vector_batch_220_284_summary.json":"4180aee7c2db32851942dd360d768b3dc9e659fe",
 "core_cache_repin_receipt.json":"205852f96292ef1642e9aa723f138bb86f5219be",
 "core_vector_batch_repin.py":"a8f93ad9694d5d54e17c9b1eea570a05ed0be7d2",
 "core_vector_repin.py":"376039cfe458b5e17b0300bbd34ceb00bbb8afc9",
 "core_chunk_summary_repin.json":"23ab5a7e151d904e04b688404ee3e3aef95f0dbd"
}
def require(ok,msg):
 if not ok:raise RuntimeError(msg)
def sha(b):return hashlib.sha256(b).hexdigest()
def pin(n):
 b=(root/n).read_bytes()
 require(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==pins[n],n)
 return b
def dump(o):return (json.dumps(o,sort_keys=True,separators=(",",":"))+"\n").encode()
def write_or_check(n,b,mode):
 p=root/n
 if p.exists():require(p.read_bytes()==b,"readback "+n)
 else:p.write_bytes(b)
def I(x):return tuple(F(int(n),int(d)) for n,d in x)
def pair(x):return [str(x.numerator),str(x.denominator)]
def summarize():
 for n in pins: pin(n)
 prior=json.loads(pin("core_vector_batch_220_284_summary.json"))
 require(prior["status"]=="PASS_COARSE_RANGE_220_284" and prior["next_coarse_j"]==284 and prior["cumulative_coarse"]==285,"prior cursor")
 records=[]; weighted={k:[F(0),F(0)] for k in ("E","R","margin")}
 files={}
 for a in range(284,348,16):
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
 out={"status":"PASS_COARSE_RANGE_284_348","range":[284,348],"previous_coarse":285,"cumulative_coarse":349,"remaining_coarse":3748,"remaining_refined":4097,"next_coarse_j":348,"rows":sum(x["rows"] for x in records),"checks":sum(x["exact_interval_containment_checks"] for x in records),"offbase":sum(x["offbase_checks"] for x in records),"positive_denominators":sum(x["positive_denominators"] for x in records),"min_D_lower":pair(min(F(*map(int,x["min_D_lower"])) for x in records)),"min_delta_lower":pair(min(F(*map(int,x["min_delta_lower"])) for x in records)),"weighted_sums":{k:[pair(x) for x in val] for k,val in weighted.items()},"weighted_margin_width":pair(width),"verification":records,"files":files,"repin_receipt_sha256":sha((root/"core_cache_repin_receipt.json").read_bytes()),"holds":["COMPLETE_CORE","REFINED","COUPLED_SHELL","INFINITE_TAIL","CONTINUUM_SIGN","WHOLE_BANK_PSD","PROPOSITION_PROMOTION"]}
 write_or_check("core_vector_batch_284_348_summary.json",dump(out),"create")
 print(out["status"],flush=True)

if __name__=="__main__":
 require(sys.flags.optimize==0,"assertions disabled")
 summarize()
