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
        p.need(p.blob(code.read_bytes())=="432b6baa61259b399680d2f34fdf2247a6d191fa","compiler pin")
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
        # Native two-module direct elaboration in an unrelated fixture namespace;
        # verify selected-output path chaining without compiling any selected source.
        with tempfile.TemporaryDirectory(prefix="nf618-pfa-native-",dir=live) as td:
            root=Path(td)
            # Lean's module name is derived relative to the explicit root.
            src=root/"src";out=root/"out";src.mkdir();out.mkdir()
            ns=src/"NF618PFAFixture";ns.mkdir()
            target=out/"NF618PFAFixture";target.mkdir()
            a=ns/"A.lean";b=ns/"B.lean"
            a.write_text("namespace NF618PFAFixture\n theorem one : True := True.intro\nend NF618PFAFixture\n")
            b.write_text("import NF618PFAFixture.A\n theorem fixture_return : True := NF618PFAFixture.one\n")
            search=os.pathsep.join([str(out),state["search"]])
            for mod,path in (("A",a),("B",b)):
                q=target/(mod+".olean")
                bounded(["lake","env","env","LEAN_PATH="+search,"lean","--root="+str(src),"-o",str(q),str(path)],live,report/("fixture-"+mod+".log"),120)
                p.need(q.is_file() and q.stat().st_size>0,"native fixture output "+mod)
            sidecars=sorted(str(q.relative_to(out)) for q in out.rglob("*") if q.is_file())
            p.need(all(q.startswith("NF618PFAFixture/") for q in sidecars),"fixture scope")
            tests.append("native_two_module_isolated_direct_compile")
        p.check_unchanged(state)
        p.need(not any(state["output"].iterdir()),"selected production output crossed")
        save("PASS_PRODUCTION_PFA_ISOLATION_AND_CHECKPOINT_FIXTURES",compiler_blob=p.blob(code.read_bytes()),
             predecessors=764, selected=77, source_nodes=841, original_audit_targets=306,
             fixture_output_paths=sidecars,production_compiler_invocations=0)
    except Exception as exc:
        save("BLOCKED_PRODUCTION_PFA",error=str(exc))
        raise

if __name__=="__main__":
    verify()
