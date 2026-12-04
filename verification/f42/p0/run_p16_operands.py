import json,re,sys,shutil
from pathlib import Path
from run_p09_batch import digest,audit,compile_one,write_json
from restore_p16 import restore
from plan_p15 import build,validate
reg=json.loads(Path(__file__).with_name("p16_registry.json").read_text())
u,a,g,tiles=build();validate(u,a,tiles)
known={n for ar in reg["archives"] for n in ar["objects"]}
allmods=sorted({t[k] for t in tiles for k in ("row_module","column_module")}-known)
assert len(allmods)==84
batch=int(sys.argv[1]); assert 0<=batch<14
wanted=allmods[6*batch:6*batch+6]
# Load the unchanged emitter definitions, excluding its tile selection entrypoint.
src=Path(__file__).with_name("generate_p15.py").read_text()
prefix=src.split("\nu,a,g,tiles=build();validate(u,a,tiles)\n")
assert len(prefix)==2
out=Path("p16-evidence");out.mkdir(exist_ok=True)
sys.argv=["generate_p15.py","archives","."]
ns={"__name__":"p16_operand_emitter"}
exec(compile(prefix[0],"generate_p15.py","exec"),ns)
for n in wanted:
    if n.startswith("P15Column"): ns["column"](int(n[-3:]),n)
    else:
        group=next(x for x in g if x[0]==int(n[-3:]))
        ns["rows"](group,n)
inventory=ns["inventory"]
assert [r["module"] for r in inventory]==wanted
assert all(r["required"]==0 for r in inventory)
write_json(out/"inventory.json",inventory)
reuse=restore(reg,Path("archives"),Path("."),["P13Bounds"])
write_json(out/"reuse.json",reuse)
summary={"admission":False,"batch":batch,"results":[]}
for r in inventory:
    n=r["module"];p=Path(n+".lean");obj=Path(".lake/build/lib/lean")/(n+".olean")
    assert digest(p)==r["sha256"]
    s=p.read_text()
    assert re.findall(r"^#print axioms (\w+)$",s,re.M)==r["axiom_names"]
    assert re.findall(r"^theorem (\w+) ",s,re.M)==r["axiom_names"]
    assert re.findall(r"^import (\w+)$",s,re.M)==["P13Bounds"]
    assert not re.search(r"\b(sorry|admit|axiom)\b",s)
    shutil.copy2(p,out/p.name)
    d=out/n;d.mkdir()
    rec={"module":n,"source_sha256":digest(p),"status":"FAIL","admission":False}
    try:
        compile_one(p,obj,d/"lean.log",d/"lean.time")
        rec["axioms"]=audit(d/"lean.log",r["axiom_names"])
        rec["object_sha256"]=digest(obj)
        dest=d/obj;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(obj,dest)
        assert digest(dest)==rec["object_sha256"]
        rec["status"]="PASS"
    finally:
        write_json(d/"receipt.json",rec)
        summary["results"].append(rec)
        write_json(out/"summary.json",summary)
    assert rec["status"]=="PASS"
