#!/usr/bin/env python3
"""P28c2: exact local mass/defect bindings and conditional original payment assembly."""
import json, re, shutil, subprocess, sys
from pathlib import Path
from run_p09_batch import digest,write_json,audit
out=Path("p28c-evidence")
root=Path(".lake/build/lib/lean")
receipt=json.loads((out/"restore.json").read_text())
assert receipt["status"]=="PASS" and receipt["admission"] is False
candidate=out/"P28Row000.lean"
assert digest(candidate)==receipt["candidate_sha256"]
text=candidate.read_text()
stage=sys.argv[1]
d=out/stage;d.mkdir(exist_ok=False)
rec={"status":"STARTED","admission":False,"stage":stage,"candidate_sha256":digest(candidate),"restore_sha256":digest(out/"restore.json")}
write_json(d/"receipt.json",rec)
def run(cmd,log):
    with log.open("w") as f:
        p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for line in p.stdout:
            print(line,end="",flush=True);f.write(line);f.flush()
        code=p.wait()
    assert code==0,(cmd,code)
def compile(src,tag):
    o=root/src.with_suffix(".olean");assert not o.exists(),str(o)
    o.parent.mkdir(parents=True,exist_ok=True)
    run(["/usr/bin/time","-o",str(d/(tag+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(src)],d/(tag+".log"))
    assert o.is_file() and o.stat().st_size>0
    dst=d/o;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,dst)
    assert digest(dst)==digest(o)
    shutil.copy2(src,d/src.name)
    rec.setdefault("objects",{})[str(o)]=digest(o)
    rec.setdefault("sources",{})[str(src)]=digest(src)
    write_json(d/"receipt.json",rec)
try:
    prior=json.loads((out/"c1-restore.json").read_text())
    assert prior["status"]=="PASS" and prior["candidate_sha256"]==digest(candidate)
    for x in prior["restored"].values():
        assert all(digest(Path(k))==v for k,v in x["objects"].items())
    names_by_stage={"wmass":["p28RowWMass"],"col":["p28RowCol"],"rowmass":["p28RowRowMass"],"defect":["p28RowDefect"],
                    "assembly":["p28Row000Valid","p28Row000Gate"]}
    names=names_by_stage[stage]
    blocks=dict(re.findall(r"(?ms)^theorem (\w+)(.*?)(?=^theorem |^#print axioms |\Z)",text))
    assert len(blocks)==17 and set(blocks)==set(json.loads((out/"p28a-receipt.json").read_text())["candidate_theorems"])
    header=text.split("theorem ",1)[0]
    if stage=="assembly":
        mods=["P28cParameters","P28cVectors"]
        for k in ["wmass","col","rowmass","defect"]:
            p=out/k/"receipt.json";r=json.loads(p.read_text())
            assert r["status"]=="PASS" and r["candidate_sha256"]==digest(candidate)
            assert set(r["axioms"])==set(names_by_stage[k])
            assert all(digest(Path(x))==v for x,v in r["objects"].items())
            mods.append("P28c2"+k.title())
        header="".join("import "+m+"\n" for m in mods)+header
        rec["remaining_hypotheses"]=["total","yMass"]
    elif stage!="defect":
        header=header.replace("import WeilDefect.Generated.NF703Cache.Data\n","")
    mod=Path("P28c2"+stage.title()+".lean")
    mod.write_text(header+"".join("theorem "+n+blocks[n] for n in names)+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n")
    compile(mod,stage)
    rec["axioms"]=audit(d/(stage+".log"),names)
    rec["status"]="PASS"
except Exception as e:
    rec.update(status="FAIL",error=str(e));raise
finally:
    write_json(d/"receipt.json",rec)
    print("P28c2",stage,rec["status"],flush=True)
