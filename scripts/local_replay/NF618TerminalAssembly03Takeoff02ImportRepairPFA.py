"""Production PFA only. No selected residual Lean source is compiled."""
import json
import os
import subprocess
import tempfile
import time
from pathlib import Path
from unittest.mock import patch
import NF618TerminalAssembly03Takeoff02Production as p
from NF618TerminalAssembly03Takeoff01Build import bounded

def reject(fn, label, expected):
    try:
        fn()
    except (RuntimeError, FileExistsError, ValueError) as e:
        p.need(expected in str(e), "wrong failure for "+label+": "+str(e))
        return label
    raise RuntimeError("unexpected success: "+label)

def fixture(root, live):
    stage=root
    output=stage/"output"
    logs=stage/"logs"
    pred=stage/"predecessor"
    for d in (output,logs,pred): d.mkdir()
    records=[]
    names=["WeilDefect.PFAFixture.M%03d"%i for i in range(77)]
    for n in names:
        q=output/p.rel(n)
        q.parent.mkdir(parents=True,exist_ok=True)
        q.write_bytes(("NONLEAN FIXTURE "+n).encode())
        path=str(q.relative_to(output))
        records.append({"module":n,"objects":{path:{"sha256":p.sha(q),"bytes":q.stat().st_size}}})
    (stage/"ProductionAudit.lean").write_text("-- fixture only\n")
    (logs/"production-audit.log").write_text("fixture only\n")
    state=dict(stage=stage,output=output,logs=logs,predecessor=pred,live=live,
               selected=names,sources={},objects={})
    return state,records

def verify():
    control=Path.cwd().resolve()
    live=control.parent/"research"
    E=control/"evidence"
    report=control.parent/"evidence"/"production-pfa"
    report.mkdir(exist_ok=False)
    tests=[]
    def save(phase, **fields):
        (report/"summary.json").write_bytes(p.canonical(dict(
            standing=phase, tests=tests, selected_compilation=0, new_admissions=0,
            mathematical_head="Batch39",takeoff_eligible=False,universal_dispatch=False,
            downstream_integration="HELD",global_promotion="HELD", **fields)))
    save("INITIAL")
    try:
        code=Path(p.__file__).resolve()
        p.need(p.blob(code.read_bytes())=="018cb5dcb65ddfb5df6a0c138e1dfa7f069decd5","compiler pin")
        tests.append("exact_frozen_compiler_blob")
        with tempfile.TemporaryDirectory(prefix="nf618-pfa-fixture-",dir=live) as td:
            root=Path(td)
            log=root/"audit.log"
            expected={"WeilDefect.PFAFixture.A":["propext"],"WeilDefect.PFAFixture.B":[]}
            good="'WeilDefect.PFAFixture.A' depends on axioms: [propext]\n'WeilDefect.PFAFixture.B' does not depend on any axioms\n"
            log.write_text(good)
            p.need(p.parse_audit(log,expected)==expected,"strict parser positive")
            tests.append("exact_audit_parser")
            for label,raw,err in [
              ("reject_missing_audit",good.splitlines()[0],"audit names"),
              ("reject_duplicate_audit",good+good,"duplicate audit"),
              ("reject_unapproved_axiom",good.replace("propext","sorryAx"),"audit axioms"),
              ("reject_wrong_allowed_axiom",good.replace("propext","Quot.sound"),"audit axioms")]:
                log.write_text(raw)
                tests.append(reject(lambda:p.parse_audit(log,expected),label,err))
            collision=root/"collision"
            p.write_new(collision,b"original")
            tests.append(reject(lambda:p.write_new(collision,b"overwrite"),"reject_existing_file","File exists"))
            p.need(collision.read_bytes()==b"original","collision mutated")
            # Use real writer against 77 synthetic records, never Lean-produced selected objects.
            f=root/"roundtrip";f.mkdir()
            s,records=fixture(f,live)
            result=p.checkpoint(s,records,{},{"fixture":True},time.monotonic()+120)
            p.need(len(result["objects"])==77 and result["archive_sha256"]==p.sha(f/"compiled.tar.gz")
                   and (f/"checkpoint.sha256").read_text().split()[0]==p.sha(f/"checkpoint.json")
                   and result["new_admissions"]==0,"fixture checkpoint")
            tests.append("77_synthetic_object_checkpoint_roundtrip")
            tests.append(reject(lambda:p.checkpoint(s,records,{}, {},time.monotonic()+120),"reject_checkpoint_overwrite","File exists"))
            f=root/"incomplete";f.mkdir()
            s,records=fixture(f,live)
            tests.append(reject(lambda:p.checkpoint(s,records[:-1],{}, {},time.monotonic()+120),"reject_incomplete_checkpoint","checkpoint membership"))
            p.need(not (f/"checkpoint.json").exists(),"incomplete receipt emitted")
            f=root/"expired";f.mkdir()
            s,records=fixture(f,live)
            tests.append(reject(lambda:p.checkpoint(s,records,{}, {},time.monotonic()-1),"reject_expired_checkpoint","aggregate timeout"))
            p.need(not (f/"checkpoint.json").exists(),"expired receipt emitted")
            f=root/"mutated";f.mkdir()
            s,records=fixture(f,live)
            q=s["output"]/next(iter(records[0]["objects"]))
            q.write_bytes(b"mutated")
            tests.append(reject(lambda:p.checkpoint(s,records,{}, {},time.monotonic()+120),"reject_mutated_object","object digest drift"))
            # Actual inherited resource guard; subprocess is a synthetic sleep, not Lean.
            tests.append(reject(lambda:bounded(["sleep","30"],live,root/"timeout.log",1),"reject_expired_native_subprocess","stage timeout"))
            # Release gate tested with no valid release and no production callback.
            release=root/"release.json";release.write_text("{}")
            tests.append(reject(lambda:p.run({},release,"0"*40),"reject_wrong_release_blob","release blob identity"))
            tests.append(reject(lambda:p.run({},release,p.blob(release.read_bytes())),"reject_unreleased_production","missing or incompatible"))
        save("FIXTURES_PASS_NATIVE_ISOLATED_PROBE_PENDING")
        state=p.prepare(live,E,control/"notes/provisional",bounded)
        p.need(not any(state["output"].iterdir()),"production output not empty")
        p.check_unchanged(state)
        tests.append("isolated_predecessor_import_and_no_selected_output")
        for src,dst in [(state["stage"]/"isolated-preflight.json","isolated-preflight.json"),
                        (state["stage"]/"PredecessorProbe.lean","PredecessorProbe.lean"),
                        (state["logs"]/"isolated-predecessor-probe.log","isolated-predecessor-probe.log")]:
            p.write_new(report/dst,src.read_bytes())
        # Same top-level project and Arithmetic namespace as the failed production module.
        # Use the real authenticated prerequisite and the real repaired compile_one helper.
        # Fixture source names are outside the actual 841-module schedule.
        import shutil
        prereq="WeilDefect.Arithmetic.ActualZetaOriginalPhysicalSemanticEndpointCache"
        names=["WeilDefect.Arithmetic.NF618ImportRepairFixtureA","WeilDefect.Arithmetic.NF618ImportRepairFixtureB"]
        p.need(prereq in {v["module"] for v in state["objects"].values()},"actual prerequisite absent")
        p.need(not set(names).intersection(state["sources"]),"fixture namespace overlap")
        with tempfile.TemporaryDirectory(prefix="nf618-import-repair-fixture-",dir=live) as td:
            root=Path(td);src=root/"src";src.mkdir()
            out=root/"candidate-only";out.mkdir()
            native_fixture=dict(state,output=out,selected=names)
            paths=[src/p.rel(n,".lean") for n in names]
            paths[0].parent.mkdir(parents=True)
            paths[0].write_text("import "+prereq+"\nnamespace NF618ImportRepairFixture\ntheorem one : True := True.intro\nend NF618ImportRepairFixture\n")
            paths[1].write_text("import "+names[0]+"\nimport "+prereq+"\ntheorem nf618_import_repair_fixture_return : True := NF618ImportRepairFixture.one\n")
            # Reproduce split-root layout using an unrelated empty front root
            # with the same project namespace, then test the unified repair.
            shadow=root/"shadow";(shadow/"WeilDefect/Arithmetic").mkdir(parents=True)
            old_search=os.pathsep.join([str(shadow),state["search"]])
            tests.append(reject(lambda:bounded(["lake","env","env","LEAN_PATH="+old_search,"lean","--root="+str(src),"-o",str(shadow/p.rel(names[0])),str(paths[0])],live,report/"split-root-negative.log",120),"reproduce_same_namespace_shadow","native subprocess failure 1"))
            p.need("ActualZetaOriginalPhysicalSemanticEndpointCache.olean" in (report/"split-root-negative.log").read_text() and "does not exist" in (report/"split-root-negative.log").read_text(),"wrong negative diagnostic")
            owned=[]
            try:
                for i,(n,path) in enumerate(zip(names,paths)):
                    stat,inv=p.compile_one(native_fixture,n,path,report/("fixture-"+str(i)+".log"),120,root=src)
                    owned.extend(inv)
                sidecars=sorted(str(q.relative_to(out)) for q in out.rglob("*") if q.is_file())
                p.need(sidecars==sorted(owned) and all(any(q==str(p.rel(n)) or q.startswith(str(p.rel(n))+".") for n in names) for q in sidecars),"fixture export membership")
                p.check_import_inventory(native_fixture)
                tests.append("same_namespace_real_predecessor_and_selected_chain")
                tests.append("candidate_only_export_and_predecessor_immutability")
                tests.append(reject(lambda:p.compile_one(native_fixture,names[0],paths[0],report/"collision.log",120,root=src),"reject_selected_recompile_collision","selected import collision"))
            finally:
                for n in names:
                    q=state["predecessor"]/p.rel(n)
                    for x in q.parent.glob(q.name+"*"):x.unlink()
            for path in paths:
                p.write_new(report/path.name,path.read_bytes())
        p.check_unchanged(state)
        p.check_import_inventory(state)
        p.need(not any(state["output"].iterdir()),"selected production output crossed")
        save("PASS_IMPORT_REPAIR_PFA_SAME_NAMESPACE",compiler_blob=p.blob(code.read_bytes()),
             predecessors=764, selected=77, source_nodes=841, original_audit_targets=306,
             fixture_output_paths=sidecars,production_compiler_invocations=0)
    except Exception as exc:
        save("BLOCKED_PRODUCTION_PFA",error=str(exc))
        raise

if __name__=="__main__":
    verify()
