"""Transport verification only; never executes Lean or admits a candidate."""
import argparse, hashlib, json, re, tarfile, zipfile
from pathlib import Path, PurePosixPath
CHUNK=32*1024**2
LIMIT=1024**3
PLAN="05e1389ed2dc28fe254ace314ef1b61fd361cad3"
PRE="c587f500deb00d67b47f6e14569c61467e962a52"
AUDIT="8aa071080fa56fc2a4ae4ecc82377d01cf0c0a5e"
SOURCE="a85cc24fa1ddb194bd51faa4e4b179f4d7554ec5"
GRAPH="2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
PARENT="00e138cdfc5c3c02258f3dbd62e5fdcc60bd27be"
def need(x,m):
    if not x: raise ValueError(m)
def h(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def sha(p):
    with p.open("rb") as f: return hashlib.file_digest(f,"sha256").hexdigest()
def safe(n):
    p=PurePosixPath(n)
    return bool(n) and not p.is_absolute() and ".." not in p.parts and str(p)==n and "\\" not in n
def objpath(n): return n.replace(".","/")+".olean"
def validate(z,plan,release,activation,result):
    names=z.namelist()
    need(len(names)==len(set(names)) and all(safe(n) for n in names),"ZIP membership")
    need(z.testzip() is None,"ZIP integrity")
    if result!="success": return {"standing":"FAILED_DIAGNOSTIC_ONLY","new_admissions":0}
    def raw(n): return z.read(n)
    def j(n): return json.loads(raw(n))
    for n,pin in (("selected-source-binding.json",SOURCE),("predecessor-object-binding.json",PRE),("original-audit-binding.json",AUDIT)):
        need(blob(raw(n))==pin,"receipt "+n)
    prefix="production/"
    def r(n): return raw(prefix+n)
    def q(n): return j(prefix+n)
    execution=q("execution.json")
    need(execution=={"standing":"PRODUCTION_RETURNED_SUCCESS","release_blob":release,"activation":activation,"mathematical_head":"Batch39","new_admissions":0,"global_promotion":"HELD"},"execution identity")
    need(q("isolated-preflight.json")=={"standing":"PASS_ISOLATED_PREDECESSOR_IMPORT_ONLY","selected_compilation":0,"new_admissions":0,"predecessors":764,"selected":77},"isolated preflight")
    cp=q("checkpoint.json")
    need(r("checkpoint.sha256").decode().strip()==h(r("checkpoint.json"))+"  checkpoint.json","checkpoint digest")
    need(cp["schema"]=="nf618-takeoff02-reduced-candidate-v1" and cp["parent"]==PARENT and cp["plan_blob"]==PLAN and cp["graph_sha256"]==GRAPH and cp["predecessor_binding_blob"]==PRE,"checkpoint identity")
    need(cp["standing"]=="CANDIDATE_COMPILED_PENDING_REMOTE_CUSTODY_AND_INDEPENDENT_POSTFLIGHT" and cp["mathematical_head"]=="Batch39" and cp["new_admissions"]==0 and cp["uncovered_residual"]==4248 and cp["conditional_remaining"]==4171 and cp["universal_dispatch"] is False and cp["downstream_integration"]==cp["global_promotion"]=="HELD","scope")
    rows=plan["closure"]["dependency_order"]
    order=[x["module"] for x in rows]
    need(len(order)==len(set(order))==77 and cp["selected_order"]==order and [x["module"] for x in cp["modules"]]==order,"order")
    inv={}
    for i,(m,row) in enumerate(zip(cp["modules"],rows)):
        need(m["source_sha256"]==row["source"]["sha256"] and m["imports"]==row["source"]["imports"],"source binding")
        need(q("progress-%03d.json"%i)==m and h(r("logs/%03d.log"%i))==m["log_sha256"],"progress/log")
        stem=objpath(m["module"])
        need(stem in m["objects"],"primary object")
        for n,v in m["objects"].items():
            need(safe(n) and (n==stem or n.startswith(stem+".")) and n not in inv and v["bytes"]>0 and re.fullmatch("[0-9a-f]{64}",v["sha256"]),"object ownership")
            inv[n]=v
    need(inv==cp["objects"],"inventory")
    # Stream the selected-only tar from the outer ZIP, no extraction.
    member=z.getinfo(prefix+"compiled.tar.gz")
    need(member.file_size==cp["archive_bytes"],"archive size")
    with z.open(member) as f: need(hashlib.file_digest(f,"sha256").hexdigest()==cp["archive_sha256"],"archive hash")
    found=set()
    with z.open(member) as f,tarfile.open(fileobj=f,mode="r|gz") as t:
        for m in t:
            need(m.isfile() and m.name in inv and m.name not in found and m.size==inv[m.name]["bytes"],"archive member")
            with t.extractfile(m) as g: need(hashlib.file_digest(g,"sha256").hexdigest()==inv[m.name]["sha256"],"member hash")
            found.add(m.name)
    need(found==set(inv),"archive completeness")
    expected={}
    for group,x in j("original-audit-binding.json").items():
        need(set(x["theorems"])==set(plan["audit_projection"]["targets"][group]),"audit group")
        for n,ax in x["theorems"].items():
            need(n not in expected and set(ax)<={"propext","Classical.choice","Quot.sound"},"audit policy")
            expected[n]=set(ax)
    need(len(expected)==306,"audit census")
    src="".join("import "+n+"\n" for n in sorted(set(plan["closure"]["roots"])))+"".join("#print axioms "+n+"\n" for n in sorted(expected))
    log=r("logs/production-audit.log")
    need(r("ProductionAudit.lean")==src.encode() and h(src.encode())==cp["audit_source_sha256"] and h(log)==cp["audit_log_sha256"],"audit binding")
    observed={}
    for n,ax in re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",log.decode()):
        need(n not in observed,"duplicate audit")
        observed[n]={x.strip() for x in ax.split(",") if x.strip()}
    need(observed==expected and {n:set(v) for n,v in cp["audit"].items()}==expected,"audit equality")
    return {"standing":"CANDIDATE_TRANSPORT_VERIFIED_PENDING_INDEPENDENT_POSTFLIGHT","modules":77,"audit_targets":306,"archive_sha256":cp["archive_sha256"],"checkpoint_sha256":h(r("checkpoint.json")),"new_admissions":0}
def pack(a):
    d=a.directory
    m=json.loads((d/"metadata.json").read_bytes())
    zpath=a.archive
    need(m["workflow_run"]["id"]==a.run and m["workflow_run"]["head_sha"]==a.activation and not m["expired"],"artifact identity")
    size=zpath.stat().st_size
    need(0<size<=LIMIT and size==m["size_in_bytes"] and sha(zpath)==m["digest"].removeprefix("sha256:"),"artifact digest/size")
    plan=a.plan.read_bytes()
    need(blob(plan)==PLAN,"plan identity")
    with zipfile.ZipFile(zpath) as z: result=validate(z,json.loads(plan),a.release,a.activation,a.result)
    parts=[]
    with zpath.open("rb") as f:
        while b:=f.read(CHUNK):
            name="part-%05d.bin"%len(parts)
            with (d/name).open("xb") as g:g.write(b)
            parts.append({"name":name,"bytes":len(b),"sha256":h(b)})
    record={"schema":"nf618-takeoff02-transport-v1","run":a.run,"attempt":a.attempt,"activation":a.activation,"release_blob":a.release,"replay_result":a.result,"artifact_id":m["id"],"archive_bytes":size,"archive_sha256":sha(zpath),"parts":parts,"result":result}
    with (d/"transport.json").open("x") as f:json.dump(record,f,sort_keys=True,indent=2);f.write("\n")
    verify(d)
def verify(d):
    r=json.loads((d/"transport.json").read_bytes())
    need(0<r["archive_bytes"]<=LIMIT and 0<len(r["parts"])<=32,"transport size")
    digest=hashlib.sha256();total=0
    for i,p in enumerate(r["parts"]):
        need(p["name"]=="part-%05d.bin"%i,"part order")
        b=(d/p["name"]).read_bytes()
        need(len(b)==p["bytes"]<=CHUNK and h(b)==p["sha256"],"part identity")
        digest.update(b);total+=len(b)
    need(total==r["archive_bytes"] and digest.hexdigest()==r["archive_sha256"],"reassembly identity")
    print(json.dumps({"transport_reassembly":"PASS","sha256":digest.hexdigest(),"bytes":total,"new_admissions":0}))
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("mode",choices=["pack","verify"]);p.add_argument("directory",type=Path)
    p.add_argument("--archive",type=Path);p.add_argument("--plan",type=Path);p.add_argument("--run",type=int);p.add_argument("--attempt",type=int);p.add_argument("--activation");p.add_argument("--release");p.add_argument("--result",choices=["success","failure","cancelled","skipped"])
    a=p.parse_args()
    if a.mode=="pack":pack(a)
    else:verify(a.directory)
