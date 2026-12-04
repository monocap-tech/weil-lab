import importlib.util,json,os,tempfile,unittest,zipfile,hashlib
from pathlib import Path
from unittest.mock import patch
spec=importlib.util.spec_from_file_location("driver",Path(__file__).with_name("run_p09_batch.py"))
d=importlib.util.module_from_spec(spec);spec.loader.exec_module(d)
class Test(unittest.TestCase):
    def test_partial_failure(self):
        with tempfile.TemporaryDirectory() as tmp:
            old=os.getcwd();os.chdir(tmp)
            try:
                p=Path("archives");p.mkdir()
                archive=p/"github-actions-artifact-14584532470.zip"
                rows=[];files=[]
                with zipfile.ZipFile(archive,"w") as z:
                    for i in range(31):
                        mod=f"Block{i:03d}";b=mod.encode()
                        z.writestr(mod+".lean",b);files.append({"file":mod+".lean","sha256":hashlib.sha256(b).hexdigest()})
                        if i:
                            a=Path("P08b"+mod+".lean");a.write_bytes(b)
                            rows.append({"module":mod,"source_sha256":d.digest(a),"required":63 if i==1 else 16 if i==30 else 64,"axiom_names":[f"t{i}_{j}" for j in range(26)]})
                    files.append({"file":"Common.lean","sha256":"unused"});z.writestr("manifest.json",json.dumps({"files":files}))
                shared=Path(".lake/build/lib/lean/P08bShared.olean");shared.parent.mkdir(parents=True);shared.write_bytes(b"shared")
                Path("P08bShared.lean").write_text("shared")
                rows.append({"module":"P08bShared","required":0,"source_sha256":d.digest("P08bShared.lean"),"axiom_names":[]})
                Path("p08b-inventory.jsonl").write_text("\n".join(map(json.dumps,rows)))
                Path("p09-parent.json").write_text("{}")
                real=d.digest
                pins={"p08b-inventory.jsonl":"d8f54b6e2d8426fa12f541b5ba810c2548b28ba3c44e3b92ea66c266767f58b5",str(shared):"0de193ac41c1214306f02d87370a1d265899a1b0149d8f61d4b87559f7039d3f",str(archive):"dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5"}
                def fake_digest(p): return pins[str(p)] if str(p) in pins else real(p)
                def fake_compile(src,obj,log,timing):
                    if src.stem=="Block003": raise RuntimeError("injected failure")
                    obj.parent.mkdir(parents=True,exist_ok=True);obj.write_bytes(b"fixture")
                    i=int(src.stem[-3:]);log.write_text("\n".join(f"'WeilDefect.t{i}_{j}' depends on axioms: [propext]" for j in range(26)))
                    timing.write_text("fixture")
                with patch.object(d,"digest",fake_digest),patch.object(d,"compile_one",fake_compile),patch.object(d.sys,"argv",["driver","1"]):
                    self.assertEqual(d.main(),1)
                out=Path("p09-evidence/B01");s=json.loads((out/"summary.json").read_text())
                self.assertEqual([s["results"][str(i)]["status"] for i in range(2,6)],["PASS","FAIL","PASS","PASS"])
                self.assertEqual(s["verified_required"],192);self.assertFalse(s["complete"])
                for i in range(2,6):
                    self.assertEqual(s["results"][str(i)]["receipt_sha256"],real(out/f"Block{i:03d}/receipt.json"))
            finally: os.chdir(old)
    def test_audit_rejects(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp)/"log"
            for s in ["","'WeilDefect.x' depends on axioms: [sorryAx]","'WeilDefect.x' does not depend on any axioms\n'WeilDefect.x' does not depend on any axioms"]:
                p.write_text(s)
                with self.assertRaises(RuntimeError): d.audit(p,["x"])
if __name__=="__main__": unittest.main()
