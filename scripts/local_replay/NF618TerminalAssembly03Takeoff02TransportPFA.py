"""Synthetic fixtures only. Never invokes produce(), prepare(), run(), or Lean."""
import copy, io, json, os, shutil, tarfile, tempfile, zipfile
from pathlib import Path
import NF618TerminalAssembly03Takeoff02Driver as d
import NF618TerminalAssembly03Takeoff02Production as p
import NF618TerminalAssembly03Takeoff02Transport as t

ROOT=Path.cwd()
NOTES="notes/provisional/"
PLAN=NOTES+"NF618W02TerminalAssembly03Takeoff02PFA_STATIC.json"
POST=NOTES+"NF618W02TerminalAssembly03Takeoff02ProductionPFARepair01Postflight.json"
CUSTODY=ROOT/"custody/run_46462734580-attempt_1"
OUT=ROOT/"transport-pfa-evidence"
TESTS=[]
def need(x,m):
    if not x: raise RuntimeError(m)
def reject(label,fn,reason):
    try: fn()
    except (ValueError,RuntimeError,FileNotFoundError) as exc:
        need(reason in str(exc),label+": "+str(exc));TESTS.append(label);return
    raise RuntimeError("unexpected success "+label)
def write(q,b):
    q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(b)
def save_zip(path,files):
    with zipfile.ZipFile(path,"w",compression=zipfile.ZIP_STORED) as z:
        for n,b in files.items(): z.writestr(n,b)
def run():
    need(not (ROOT/d.RELEASE).exists() and not (ROOT/d.ACTIVE).exists(),"live activation absent")
    reject("reject_dormant_marker",lambda:d.gate(ROOT,d.MARKER),"release not activated")
    reject("reject_missing_live_release",lambda:d.gate(ROOT,"0"*40),"No such file")
    plan=p.load(ROOT/PLAN)
    with tempfile.TemporaryDirectory(prefix="nf618-transport-fixture-") as td:
        root=Path(td);control=root/"control";control.mkdir()
        for path in (d.DRIVER,d.TRANSPORT,d.TEMPLATE,PLAN,POST,NOTES+"NF618CustodyHold.json"):
            write(control/path,(ROOT/path).read_bytes())
        release=dict(standing="PASS_TAKEOFF02_PRODUCTION_RELEASE",parent=p.PARENT,plan_blob=p.PLAN,
                     production_pfa_postflight_blob=d.POST,compiler_sha256=p.sha(Path(p.__file__)),
                     driver_blob=p.blob((control/d.DRIVER).read_bytes()),transport_blob=p.blob((control/d.TRANSPORT).read_bytes()),
                     template_blob=p.blob((control/d.TEMPLATE).read_bytes()),
                     selected_order=[x["module"] for x in plan["closure"]["dependency_order"]],
                     allow_selected_compilation=True,allow_universal_dispatch=False,allow_admission=False)
        def install(r):
            raw=p.canonical(r);pin=p.blob(raw)
            write(control/d.RELEASE,raw)
            write(control/d.ACTIVE,(control/d.TEMPLATE).read_bytes().replace(d.MARKER.encode(),pin.encode()))
            return pin
        pin=install(release)
        need(d.gate(control,pin)==release,"fixture gate")
        TESTS.append("isolated_fixture_gate_positive")
        reject("reject_wrong_release_pin",lambda:d.gate(control,"0"*40),"release pin")
        wrong=dict(release,allow_admission=True);bad=install(wrong)
        reject("reject_admission_permission",lambda:d.gate(control,bad),"release scope")
        wrong=dict(release,selected_order=list(reversed(release["selected_order"])));bad=install(wrong)
        reject("reject_wrong_order_release",lambda:d.gate(control,bad),"selected order")
        pin=install(release)
        with (control/d.ACTIVE).open("ab") as f:f.write(b"\n")
        reject("reject_activation_drift",lambda:d.gate(control,pin),"activation derivation")
        pin=install(release)
        with (control/d.TRANSPORT).open("ab") as f:f.write(b"\n")
        reject("reject_transport_drift",lambda:d.gate(control,pin),"transport_blob")
        # Synthetic payload bytes use actual schedule names only to exercise exact verifier.
        # No object below is a Lean compiler output.
        files={n:(CUSTODY/n).read_bytes() for n in ("selected-source-binding.json","predecessor-object-binding.json","original-audit-binding.json")}
        pref="production/"
        activation="f"*40
        files[pref+"execution.json"]=p.canonical(dict(standing="PRODUCTION_RETURNED_SUCCESS",release_blob=pin,activation=activation,mathematical_head="Batch39",new_admissions=0,global_promotion="HELD"))
        files[pref+"isolated-preflight.json"]=p.canonical(dict(standing="PASS_ISOLATED_PREDECESSOR_IMPORT_ONLY",selected_compilation=0,new_admissions=0,predecessors=764,selected=77))
        inventory={};records=[];tar=io.BytesIO()
        with tarfile.open(fileobj=tar,mode="w:gz") as archive:
            for i,row in enumerate(plan["closure"]["dependency_order"]):
                n=row["module"];path=t.objpath(n);b=("NOT A LEAN OBJECT: FIXTURE "+n).encode()
                info=tarfile.TarInfo(path);info.size=len(b);archive.addfile(info,io.BytesIO(b))
                v=dict(bytes=len(b),sha256=t.h(b));inventory[path]=v
                log=b"SYNTHETIC FIXTURE LOG ONLY\n";files[pref+"logs/%03d.log"%i]=log
                rec=dict(module=n,source_sha256=row["source"]["sha256"],imports=row["source"]["imports"],objects={path:v},resources={"fixture":True},log_sha256=t.h(log))
                records.append(rec);files[pref+"progress-%03d.json"%i]=p.canonical(rec)
        audit={n:ax for group in json.loads(files["original-audit-binding.json"]).values() for n,ax in group["theorems"].items()}
        src=("".join("import "+n+"\n" for n in sorted(set(plan["closure"]["roots"])))+"".join("#print axioms "+n+"\n" for n in sorted(audit))).encode()
        log="".join("'"+n+"' "+("depends on axioms: ["+", ".join(ax)+"]" if ax else "does not depend on any axioms")+"\n" for n,ax in sorted(audit.items())).encode()
        files[pref+"ProductionAudit.lean"]=src;files[pref+"logs/production-audit.log"]=log
        files[pref+"compiled.tar.gz"]=tar.getvalue()
        cp=dict(schema="nf618-takeoff02-reduced-candidate-v1",parent=p.PARENT,plan_blob=p.PLAN,graph_sha256=p.GRAPH,predecessor_binding_blob=t.PRE,standing="CANDIDATE_COMPILED_PENDING_REMOTE_CUSTODY_AND_INDEPENDENT_POSTFLIGHT",mathematical_head="Batch39",new_admissions=0,uncovered_residual=4248,conditional_remaining=4171,universal_dispatch=False,downstream_integration="HELD",global_promotion="HELD",selected_order=release["selected_order"],modules=records,objects=inventory,archive_sha256=t.h(tar.getvalue()),archive_bytes=len(tar.getvalue()),audit=audit,audit_source_sha256=t.h(src),audit_log_sha256=t.h(log),resources={"fixture":True})
        def update(f,c):
            f[pref+"checkpoint.json"]=p.canonical(c);f[pref+"checkpoint.sha256"]=(t.h(f[pref+"checkpoint.json"])+"  checkpoint.json\n").encode()
        update(files,cp)
        zpath=root/"fixture.zip"
        def validate(f,result="success"):
            save_zip(zpath,f)
            with zipfile.ZipFile(zpath) as z:return t.validate(z,plan,pin,activation,result)
        need(validate(files)["modules"]==77,"positive fixture");TESTS.append("synthetic_77_object_306_audit_verification")
        need(validate(files,"failure")["standing"]=="FAILED_DIAGNOSTIC_ONLY","failed execution classified");TESTS.append("failure_with_complete_checkpoint_not_candidate")
        for label,key,reason in [("reject_log_drift",pref+"logs/000.log","progress/log"),("reject_archive_drift",pref+"compiled.tar.gz","archive size"),("reject_receipt_drift","selected-source-binding.json","receipt"),("reject_audit_log_drift",pref+"logs/production-audit.log","audit binding")]:
            f=dict(files);f[key]+=b"x";reject(label,lambda:validate(f),reason)
        for label,key,value,reason in [("reject_admission_checkpoint","new_admissions",1,"scope"),("reject_checkpoint_order","selected_order",list(reversed(cp["selected_order"])),"order"),("reject_checkpoint_inventory","objects",{},"inventory"),("reject_checkpoint_audit","audit",{},"audit equality")]:
            c=dict(cp);c[key]=value;f=dict(files);update(f,c);reject(label,lambda:validate(f),reason)
        # Exercise pack/verify at real 32 MiB boundary, but only on explicitly diagnostic bytes.
        OUT.mkdir()
        write(OUT/"FIXTURE_ONLY.txt",b"NONPRODUCTION TRANSPORT FIXTURE. ZERO LEAN COMPILATION.\n")
        write(OUT/"partition-fixture.bin",b"NF618 NONPRODUCTION FIXTURE\n"*1300000)
        need((OUT/"partition-fixture.bin").stat().st_size>t.CHUNK,"partition fixture size")
        need(not (ROOT/d.RELEASE).exists() and not (ROOT/d.ACTIVE).exists(),"live activation crossed")
        write(OUT/"summary.json",p.canonical(dict(standing="PASS_TRANSPORT_PFA_LOCAL_FIXTURES",tests=TESTS,selected_compilation=0,production_invocations=0,new_admissions=0,takeoff_eligible=False,fixture_only=True)))
if __name__=="__main__":run()
