"""Frozen production wrapper. No execution without a separately pinned release."""
import argparse, json, shutil, subprocess, sys
from pathlib import Path
import NF618TerminalAssembly03Takeoff02Production as p

POST = "4615bb9a0e2cc0c7e512e642386b10c3cae50508"
COMPILER = "018cb5dcb65ddfb5df6a0c138e1dfa7f069decd5"
IMPORT_REPAIR_POST = "e43eb75cd57bffb1b1349d7c00df903b35a30ad2"
SUPERSEDED_RELEASE = "f88e9aefb07b8be8c15fd8915ad133b13daa61ba"
RELEASE = "notes/provisional/NF618W02TerminalAssembly03Takeoff02ProductionRelease.json"
TEMPLATE = "notes/provisional/NF618Takeoff02ProductionWorkflow.yml.in"
ACTIVE = ".github/workflows/nf618-terminal-production-assembly03-02.yml"
DRIVER = "scripts/local_replay/NF618TerminalAssembly03Takeoff02Driver.py"
TRANSPORT = "scripts/local_replay/NF618TerminalAssembly03Takeoff02Transport.py"
MARKER = "UNRELEASED_TAKEOFF02_BLOB"

def gate(control, pin):
    p.need(len(pin)==40 and all(c in "0123456789abcdef" for c in pin), "release not activated")
    raw=(control/RELEASE).read_bytes()
    p.need(p.blob(raw)==pin,"release pin")
    r=json.loads(raw)
    p.need(r["standing"]=="PASS_TAKEOFF02_PRODUCTION_RELEASE" and r["parent"]==p.PARENT and r["plan_blob"]==p.PLAN,"release identity")
    p.need(r["production_pfa_postflight_blob"]==POST,"release postflight pin")
    post=control/"notes/provisional/NF618W02TerminalAssembly03Takeoff02ProductionPFARepair01Postflight.json"
    p.need(p.blob(post.read_bytes())==POST and p.load(post)["standing"]=="PASS_INDEPENDENT_PRODUCTION_PFA_REPAIR01_POSTFLIGHT_EVIDENCE","accepted postflight")
    repair=control/"notes/provisional/NF618W02TerminalAssembly03Takeoff02ImportRepairPFAPostflight.json"
    p.need(r["import_repair_postflight_blob"]==IMPORT_REPAIR_POST and p.blob(repair.read_bytes())==IMPORT_REPAIR_POST,"import repair postflight identity")
    accepted=p.load(repair)
    p.need(accepted["standing"]=="PASS_INDEPENDENT_IMPORT_REPAIR_PFA_POSTFLIGHT_EVIDENCE" and accepted["pins"]["compiler"]==COMPILER,"import repair acceptance")
    p.need(r["supersedes_release_blob"]==SUPERSEDED_RELEASE and pin!=SUPERSEDED_RELEASE,"superseded release")
    p.need(r["compiler_blob"]==COMPILER,"released compiler blob")
    p.need(p.blob(Path(p.__file__).read_bytes())==COMPILER and r["compiler_sha256"]==p.sha(Path(p.__file__)),"compiler identity")
    for key,path in (("driver_blob",DRIVER),("transport_blob",TRANSPORT),("template_blob",TEMPLATE)):
        p.need(p.blob((control/path).read_bytes())==r[key],key)
    template=(control/TEMPLATE).read_bytes()
    p.need(template.count(MARKER.encode())==1 and (control/ACTIVE).read_bytes()==template.replace(MARKER.encode(),pin.encode()),"activation derivation")
    plan=control/"notes/provisional/NF618W02TerminalAssembly03Takeoff02PFA_STATIC.json"
    p.need(p.blob(plan.read_bytes())==p.PLAN and r["selected_order"]==[x["module"] for x in p.load(plan)["closure"]["dependency_order"]],"selected order")
    p.need(r["allow_selected_compilation"] is True and r["allow_universal_dispatch"] is False and r["allow_admission"] is False,"release scope")
    hold=p.load(control/"notes/provisional/NF618CustodyHold.json")
    p.need(hold["allow_terminal_universal_assembly"] and not any(hold[k] for k in ("allow_downstream_integration","allow_global_promotion","allow_global_merge")),"hold")
    return r

def produce(control,pin):
    from NF618TerminalAssembly03Takeoff01Build import bounded
    gate(control,pin)
    live=control.parent/"research"
    evidence=control/"evidence"
    export=control.parent/"evidence"/"production"
    export.mkdir()
    stage=evidence/"takeoff02-production"
    success=False
    try:
        state=p.prepare(live,evidence,control/"notes/provisional",bounded)
        p.run(state,control/RELEASE,pin)
        success=True
    finally:
        if stage.is_dir():
            for name in ("isolated-preflight.json","PredecessorProbe.lean","ProductionAudit.lean"):
                if (stage/name).is_file(): shutil.copyfile(stage/name,export/name)
            for q in sorted(stage.glob("progress-*.json")): shutil.copyfile(q,export/q.name)
            if (stage/"logs").is_dir(): shutil.copytree(stage/"logs",export/"logs")
            if success:
                for name in ("compiled.tar.gz","checkpoint.json","checkpoint.sha256"):
                    shutil.copyfile(stage/name,export/name)
        p.write_new(export/"execution.json",p.canonical({"standing":"PRODUCTION_RETURNED_SUCCESS" if success else "FAILED_DIAGNOSTIC_ONLY","release_blob":pin,"activation":subprocess.check_output(["git","rev-parse","HEAD"],cwd=control,text=True).strip(),"mathematical_head":"Batch39","new_admissions":0,"global_promotion":"HELD"}))

if __name__=="__main__":
    a=argparse.ArgumentParser()
    a.add_argument("mode",choices=["gate","produce"])
    a.add_argument("pin")
    args=a.parse_args()
    control=Path.cwd().resolve()
    if args.mode=="gate": gate(control,args.pin)
    else: produce(control,args.pin)
