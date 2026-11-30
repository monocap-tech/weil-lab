"""NF618 Takeoff02 guarded direct production; no import-time execution.
Call prepare after a fresh native PFA. Production requires a later release file.
No workflow dispatch or admission is implemented here.
"""
import gzip
import hashlib
import json
import os
import re
import shutil
import subprocess
import tarfile
import time
from pathlib import Path

PARENT = "00e138cdfc5c3c02258f3dbd62e5fdcc60bd27be"
PLAN = "05e1389ed2dc28fe254ace314ef1b61fd361cad3"
GRAPH = "2a94becec01db6d4f73db58c6c07219c9d27a6b5e970d311a42cdc30040e17f0"
RECEIPTS = {
    "selected-source-binding.json": "a85cc24fa1ddb194bd51faa4e4b179f4d7554ec5",
    "predecessor-object-binding.json": "c587f500deb00d67b47f6e14569c61467e962a52",
    "original-audit-binding.json": "8aa071080fa56fc2a4ae4ecc82377d01cf0c0a5e",
}
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
MODULE_TIMEOUT = 1200
TOTAL_TIMEOUT = 7200
AUDIT_TIMEOUT = 1200
GIB = 1024**3

def need(condition, message):
    if not condition:
        raise RuntimeError(message)

def sha(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()

def canonical(obj):
    return (json.dumps(obj, sort_keys=True, indent=2) + "\n").encode()

def write_new(path, data):
    with path.open("xb") as f:
        f.write(data)

def load(path):
    return json.loads(path.read_bytes())

def rel(n, suffix=".olean"):
    need(re.fullmatch(r"WeilDefect(?:\.[A-Za-z_][A-Za-z_0-9]*)+", n), "invalid module: " + n)
    return Path(n.replace(".", "/") + suffix)

def regular(path):
    return path.is_file() and not path.is_symlink() and not any(p.is_symlink() for p in path.parents)

def floors(live, stage, initial=False):
    mem = int(re.search(r"MemAvailable:\s*(\d+)", Path("/proc/meminfo").read_text()).group(1))*1024
    need(mem >= 1536*1024**2, "memory floor")
    for root in (live, stage):
        need(shutil.disk_usage(root).free >= (40 if initial else 12)*GIB, "disk floor")
    need(os.sched_getaffinity(0), "CPU availability")

def parse_audit(log, expected):
    found = {}
    for n, ax in re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", log.read_text()):
        need(n not in found, "duplicate audit " + n)
        found[n] = sorted(x.strip() for x in ax.split(",") if x.strip())
    need(set(found) == set(expected), "audit names")
    need(all(set(v) == set(expected[n]) and set(v) <= ALLOWED for n,v in found.items()), "audit axioms")
    return found

def prepare(live, evidence, notes, bounded):
    """Nonproduction: validate fresh PFA receipts and construct isolated paths."""
    live, evidence, notes = [Path(x).resolve(strict=True) for x in (live, evidence, notes)]
    plan_path = notes/"NF618W02TerminalAssembly03Takeoff02PFA_STATIC.json"
    need(blob(plan_path.read_bytes()) == PLAN, "static plan pin")
    p = load(plan_path)
    post = load(notes/"NF618W02TerminalAssembly03Takeoff02PFARepair01Postflight.json")
    need(post["standing"] == "PASS_INDEPENDENT_NATIVE_PFA_REPAIR01_POSTFLIGHT_EVIDENCE", "postflight acceptance")
    need(post["pins"]["static_plan"] == PLAN and post["pins"]["graph_sha256"] == GRAPH, "postflight pins")
    hold = load(notes/"NF618CustodyHold.json")
    need(hold["allow_terminal_universal_assembly"] and not any(hold[k] for k in ("allow_downstream_integration","allow_global_promotion","allow_global_merge")), "scope hold")
    native = load(evidence/"takeoff02-native-pfa-summary.json")
    need(native["status"] == "PASS_NATIVE_PFA_IMPORT_AND_SOURCE_BINDING" and native["graph_sha256"] == GRAPH, "fresh PFA")
    need((native["source_modules"],native["predecessor_objects"],native["selected_modules"],native["original_audit_targets"]) == (841,764,77,306), "PFA census")
    need(native["selected_compilation"] == native["new_admissions"] == 0 and not native["universal_dispatch"] and not native["takeoff_eligible"], "PFA boundary")
    for name,pin in RECEIPTS.items():
        need(blob((evidence/name).read_bytes()) == pin, "fresh receipt drift " + name)
    sources = load(evidence/"selected-source-binding.json")
    objects = load(evidence/"predecessor-object-binding.json")
    original = load(evidence/"original-audit-binding.json")
    pre = p["closure"]["preexisting"]
    rows = p["closure"]["dependency_order"]
    pre_names = {x["module"] for x in pre}
    selected = [x["module"] for x in rows]
    need(len(pre_names) == len(pre) == 764 and len(set(selected)) == len(selected) == 77 and not pre_names.intersection(selected), "closure census")
    need(sources["graph_sha256"] == GRAPH and sources["sources"] == {x["module"]:x["source"]["sha256"] for x in pre+rows}, "source binding")
    external = set(p["closure"]["external_imports"])
    def dependencies(row, available):
        return all(n in (available if n.startswith("WeilDefect.") else external) for n in row["source"]["imports"])
    need(all(dependencies(x,pre_names) for x in pre), "predecessor closure")
    available = set(pre_names)
    for row in rows:
        need(dependencies(row, available), "dependency order " + row["module"])
        available.add(row["module"])
    base = live/".lake/build/lib/lean"
    need(set(objects) == {str(Path(".lake/build/lib/lean")/rel(n)) for n in pre_names}, "object census")
    expected = {}
    for group,entry in original.items():
        need(set(entry["theorems"]) == set(p["audit_projection"]["targets"][group]), "audit group names")
        for n, ax in entry["theorems"].items():
            need(n not in expected and re.fullmatch(r"WeilDefect(?:\.[A-Za-z_][A-Za-z_0-9]*)+",n) and set(ax) <= ALLOWED, "audit target " + n)
            expected[n] = ax
    need(len(expected) == 306, "audit census")
    stage = evidence/"takeoff02-production"
    need(not stage.exists() and not stage.is_symlink(), "fresh staging required")
    floors(live, evidence, True)
    stage.mkdir()
    need(live.stat().st_dev == stage.stat().st_dev, "bounded monitor must cover staging filesystem")
    predecessor, output, logs = [stage/n for n in ("predecessor","output","logs")]
    for d in (predecessor,output,logs): d.mkdir()
    for path,v in objects.items():
        q = live/path
        need(regular(q) and q.stat().st_size == v["bytes"] and sha(q) == v["sha256"], "live predecessor " + path)
        dest = predecessor/rel(v["module"])
        dest.parent.mkdir(parents=True,exist_ok=True)
        need(not dest.exists(), "predecessor collision")
        shutil.copyfile(q,dest)
        need(sha(dest) == v["sha256"], "isolated predecessor digest")
        dest.chmod(0o444)
    for row in pre+rows:
        q = live/rel(row["module"],".lean")
        need(regular(q) and sha(q) == row["source"]["sha256"], "live source " + row["module"])
    need(all(not (base/rel(n)).exists() for n in selected), "selected object already in live path")
    # Preserve all Lake-provided external search roots, but remove the project's
    # broad build root; do not resolve undeclared WeilDefect imports from it.
    path = subprocess.check_output(["lake","env","printenv","LEAN_PATH"],cwd=live,text=True,timeout=60).strip()
    need(path and all(path.split(os.pathsep)), "empty Lean search root")
    paths = [((live/part).resolve() if not Path(part).is_absolute() else Path(part).resolve()) for part in path.split(os.pathsep)]
    need(paths.count(base.resolve()) == 1, "expected unique project import root")
    ext = [x for x in paths if x != base.resolve()]
    need(all(not (x/"WeilDefect").exists() for x in ext), "external project shadow")
    search = os.pathsep.join(map(str,[predecessor]+ext))  # exactly one WeilDefect import root
    state = dict(live=live,stage=stage,predecessor=predecessor,output=output,logs=logs,
                 objects=objects,rows=rows,selected=selected,expected=expected,
                 roots=p["closure"]["roots"],sources=sources["sources"],search=search,bounded=bounded)
    # An independent PFA may exercise this predecessor-only probe before release.
    roots = sorted(pre_names-{n for x in pre for n in x["source"]["imports"] if n in pre_names})
    probe = stage/"PredecessorProbe.lean"
    write_new(probe, "".join("import "+n+"\n" for n in sorted(set(roots)|external)).encode())
    bounded(["lake","env","env","LEAN_PATH="+search,"lean",str(probe)],live,logs/"isolated-predecessor-probe.log",AUDIT_TIMEOUT)
    check_unchanged(state)
    check_import_inventory(state)
    write_new(stage/"isolated-preflight.json",canonical({"standing":"PASS_ISOLATED_PREDECESSOR_IMPORT_ONLY","selected_compilation":0,"new_admissions":0,"predecessors":764,"selected":77}))
    return state

def check_unchanged(s):
    for path,v in s["objects"].items():
        for q in (s["live"]/path,s["predecessor"]/rel(v["module"])):
            need(regular(q) and sha(q) == v["sha256"],"predecessor drift "+path)
    base=s["live"]/".lake/build/lib/lean"
    need(all(not (base/rel(n)).exists() for n in s["selected"]),"live selected overwrite")
    for n,h in s["sources"].items():
        q=s["live"]/rel(n,".lean")
        need(regular(q) and sha(q)==h,"source drift "+n)

def check_import_inventory(s):
    """Only authenticated predecessors and already exported selected objects may resolve."""
    pred = {str(rel(v["module"])) for v in s["objects"].values()}
    exported = {str(q.relative_to(s["output"])) for q in s["output"].rglob("*") if q.is_file()}
    need(not pred.intersection(exported), "predecessor/export overlap")
    actual = {str(q.relative_to(s["predecessor"])) for q in s["predecessor"].rglob("*") if q.is_file()}
    need(actual == pred | exported, "unified import inventory")
    for n in exported:
        a,b = s["predecessor"]/n,s["output"]/n
        need(regular(a) and regular(b) and sha(a)==sha(b), "selected import/export drift "+n)

def compile_one(s,n,source,log,seconds,root=None):
    """Compile into the single import tree, export only new module-owned files."""
    check_unchanged(s)
    check_import_inventory(s)
    need(n in s["selected"], "unselected module")
    q=s["predecessor"]/rel(n)
    q.parent.mkdir(parents=True,exist_ok=True)
    need(not any(q.parent.glob(q.name+"*")), "selected import collision")
    args=["lake","env","env","LEAN_PATH="+s["search"],"lean"]
    if root is not None: args.append("--root="+str(root))
    stat=s["bounded"](args+["-o",str(q),str(source)],s["live"],log,seconds)
    need(regular(q) and q.stat().st_size>0,"missing compiled module "+n)
    files=sorted(q.parent.glob(q.name+"*"))
    need(all(regular(x) and x.stat().st_size>0 and (x==q or x.name.startswith(q.name+".")) for x in files),"invalid output")
    inventory={}
    for x in files:
        path=str(x.relative_to(s["predecessor"]))
        dest=s["output"]/path
        dest.parent.mkdir(parents=True,exist_ok=True)
        with x.open("rb") as a,dest.open("xb") as b: shutil.copyfileobj(a,b)
        x.chmod(0o444);dest.chmod(0o444)
        need(sha(dest)==sha(x),"export copy digest")
        inventory[path]={"sha256":sha(dest),"bytes":dest.stat().st_size}
    check_unchanged(s)
    check_import_inventory(s)
    return stat,inventory

def checkpoint(s, records, audit, resources, deadline):
    """Write a candidate-only reduced archive and exact digest receipt."""
    stage, output = s["stage"], s["output"]
    paths = sorted({p for row in records for p in row["objects"]})
    actual = {str(p.relative_to(output)) for p in output.rglob("*") if p.is_file()}
    need(set(paths)==actual and len(records)==77,"checkpoint membership")
    inventory = {n:{"sha256":sha(output/n),"bytes":(output/n).stat().st_size} for n in paths}
    for row in records:
        need(all(inventory[n]==v for n,v in row["objects"].items()),"object digest drift")
    archive=stage/"compiled.tar.gz"
    with archive.open("xb") as raw:
        with gzip.GzipFile(filename="",mode="wb",fileobj=raw,mtime=0) as gz:
            with tarfile.open(fileobj=gz,mode="w|") as tar:
                for n in paths:
                    q=output/n
                    need(regular(q),"checkpoint nonregular file")
                    info=tarfile.TarInfo(n)
                    info.size=q.stat().st_size
                    info.mode=0o444
                    with q.open("rb") as f: tar.addfile(info,f)
    found={}
    with tarfile.open(archive,"r:gz") as tar:
        for member in tar:
            need(member.isfile() and member.name in inventory and member.name not in found,"archive member")
            with tar.extractfile(member) as f:
                found[member.name]={"sha256":hashlib.file_digest(f,"sha256").hexdigest(),"bytes":member.size}
    need(found==inventory,"archive round-trip")
    check_unchanged(s)
    floors(s["live"],stage)
    need(time.monotonic()<deadline,"aggregate timeout before candidate receipt")
    receipt={"schema":"nf618-takeoff02-reduced-candidate-v1","parent":PARENT,"plan_blob":PLAN,"graph_sha256":GRAPH,
             "standing":"CANDIDATE_COMPILED_PENDING_REMOTE_CUSTODY_AND_INDEPENDENT_POSTFLIGHT",
             "mathematical_head":"Batch39","new_admissions":0,"uncovered_residual":4248,"conditional_remaining":4171,
             "universal_dispatch":False,"downstream_integration":"HELD","global_promotion":"HELD",
             "archive_sha256":sha(archive),"archive_bytes":archive.stat().st_size,"objects":inventory,
             "predecessor_binding_blob":RECEIPTS["predecessor-object-binding.json"],
             "selected_order":s["selected"],"modules":records,"audit":audit,"resources":resources,
             "audit_source_sha256":sha(stage/"ProductionAudit.lean"),"audit_log_sha256":sha(s["logs"]/"production-audit.log")}
    write_new(stage/"checkpoint.json",canonical(receipt))
    write_new(stage/"checkpoint.sha256",(sha(stage/"checkpoint.json")+"  checkpoint.json\n").encode())
    return receipt

def run(s, release_path, release_blob):
    """Compile exactly the selected tranche, only after a separate release."""
    raw=Path(release_path).read_bytes()
    need(blob(raw)==release_blob, "release blob identity; caller must bind independently accepted release")
    release=json.loads(raw)
    need(release.get("standing")=="PASS_TAKEOFF02_PRODUCTION_RELEASE" and release.get("parent")==PARENT
         and release.get("plan_blob")==PLAN and release.get("compiler_sha256")==sha(Path(__file__).resolve())
         and release.get("selected_order")==s["selected"] and release.get("allow_selected_compilation") is True
         and release.get("allow_universal_dispatch") is False and release.get("allow_admission") is False,
         "missing or incompatible separate Takeoff02 release")
    need(load(s["stage"]/"isolated-preflight.json")["standing"]=="PASS_ISOLATED_PREDECESSOR_IMPORT_ONLY","isolated PFA")
    need(not any(s["output"].iterdir()),"nonempty output")
    check_unchanged(s)
    start=time.monotonic()
    def remaining(cap):
        left=int(TOTAL_TIMEOUT-(time.monotonic()-start))
        need(left>0,"aggregate timeout")
        return min(left,cap)
    records=[]
    for i,row in enumerate(s["rows"]):
        n=row["module"]
        floors(s["live"],s["stage"])
        check_unchanged(s)
        log=s["logs"]/("%03d.log"%i)
        stat,inventory=compile_one(s,n,rel(n,".lean"),log,remaining(MODULE_TIMEOUT))
        records.append({"module":n,"source_sha256":row["source"]["sha256"],"imports":row["source"]["imports"],
                        "objects":inventory,"resources":stat,"log_sha256":sha(log)})
        check_unchanged(s)
        write_new(s["stage"]/("progress-%03d.json"%i),canonical(records[-1]))
    audit_src=s["stage"]/"ProductionAudit.lean"
    write_new(audit_src,("".join("import "+n+"\n" for n in sorted(set(s["roots"])))+
                         "".join("#print axioms "+n+"\n" for n in sorted(s["expected"]))).encode())
    stats=s["bounded"](["lake","env","env","LEAN_PATH="+s["search"],"lean",str(audit_src)],
                       s["live"],s["logs"]/"production-audit.log",remaining(AUDIT_TIMEOUT))
    audit=parse_audit(s["logs"]/"production-audit.log",s["expected"])
    check_unchanged(s)
    check_import_inventory(s)
    remaining(TOTAL_TIMEOUT)
    receipt=checkpoint(s,records,audit,stats,start+TOTAL_TIMEOUT)
    need(time.monotonic()-start<TOTAL_TIMEOUT,"aggregate checkpoint timeout; candidate not eligible")
    return receipt
