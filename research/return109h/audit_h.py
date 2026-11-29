#!/usr/bin/env python3
"""Named audits in an assembled F checkout.
Usage: python3 audit_h.py f PLAN_JSON EVIDENCE_DIR      (re-audit of the 111 stage F names)
       python3 audit_h.py h SOURCE_DIR EVIDENCE_DIR     (RETURN109-H and its kernel suppliers)
Every audited name is printed to stdout as: NAMED <name> <axioms>.
"""
import hashlib, json, pathlib, re, subprocess, sys

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
PLAN_BLOB = "50c89f19afe96b178ad531bd2f2ab3f46592a006"
RECON = "d3067677cad7a0a583ef14b5466018dfad5f0afe"
SUPPLIERS = [
    ("WeilDefect/MasterRecon/V10A2.lean", "2dbad9ec81aa2153bacf7039debd51abf69b0102"),
    ("WeilDefect/MasterReturn/KernelCompleteness.lean", "0fb7619245462b9f778d794596187f4e0d1e1443"),
    ("WeilDefect/MasterReturn/MellinKernelCore.lean", "f3a3b8cf4b26ff8feb5ccf3fbfd11fad3fefadab"),
]
SOURCES = [
    ("LogCarrierGammaRemainderBound", "ea0d7f49921f7f14602d60e5b978bcfbc8695f2c"),
    ("LogCarrierCompactFactor", "3b983aaa1507b552309e8dd28e2970d101e59ef7"),
    ("LogCarrierFullKernel", "9145ed222b3d95f7da6ff102beb551d96a3e3cbd"),
]

def digest(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def audit(module, count, expected, output):
    path = pathlib.Path(module.replace(".", "/") + ".lean")
    names = re.findall(r"^#print axioms (\S+)$", path.read_text(), re.M)
    assert len(names) == count == len(set(names)), module
    if expected is not None:
        assert names == expected, module
    for suffix, cmd in [("build", ["lake", "build", module]),
                        ("audit", ["lake", "env", "lean", str(path)])]:
        logfile = output / (module + "." + suffix + ".log")
        with logfile.open("wb") as log:
            p = subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT)
        if p.returncode != 0:
            raw = logfile.read_text(errors="replace")
            print("FAILED", module, suffix, p.returncode, flush=True)
            print("LOG TAIL:", raw[-24000:], flush=True)
        assert p.returncode == 0, (module, suffix, p.returncode)
    log = (output / (module + ".audit.log")).read_text()
    results = []
    for name in names:
        found = re.findall(r"'" + re.escape(name) + r"' depends on axioms: \[([^\]]*)\]", log)
        none = log.count("'" + name + "' does not depend on any axioms")
        assert len(found) + none == 1, (name, "missing or duplicate audit")
        axioms = {x.strip() for x in found[0].split(",") if x.strip()} if found else set()
        assert axioms <= ALLOWED, (name, sorted(axioms - ALLOWED))
        results.append({"name": name, "axioms": sorted(axioms)})
        print("NAMED", name, sorted(axioms), flush=True)
    print("MODULE PASS", module, count, "blob", digest(path.read_bytes()), flush=True)
    return results

def main():
    if not __debug__:
        raise RuntimeError("verification requires assertions enabled")
    assert len(sys.argv) == 4, __doc__
    mode = sys.argv[1]
    source, output = map(pathlib.Path, sys.argv[2:])
    output.mkdir(parents=True, exist_ok=False)
    results, passed, total = [], False, 0
    try:
        if mode == "f":
            raw = source.read_bytes()
            assert digest(raw) == PLAN_BLOB, "audit plan drift"
            plan = json.loads(raw)
            entries = [m for s in plan["stages"] for m in s["modules"]]
            total = plan["total"]
            assert total == 111 == sum(len(m["targets"]) for m in entries)
            for m in entries:
                path = pathlib.Path(m["module"].replace(".", "/") + ".lean")
                assert digest(path.read_bytes()) == m["blob"], m["module"]
                results += audit(m["module"], len(m["targets"]), m["targets"], output)
            assert len(results) == total == len({r["name"] for r in results})
            print("STAGE PASS F-REAUDIT", len(results), flush=True)
        else:
            assert mode == "h"
            for rel, blob in SUPPLIERS:
                target = pathlib.Path(rel)
                data = subprocess.check_output(["git", "show", RECON + ":" + rel])
                assert digest(data) == blob, rel
                if target.exists():
                    assert digest(target.read_bytes()) == blob, rel
                else:
                    target.write_bytes(data)
            for module, blob in SOURCES:
                data = (source / (module + ".lean")).read_bytes()
                assert digest(data) == blob, module
                target = pathlib.Path("WeilDefect/MasterReturn") / (module + ".lean")
                if target.exists():
                    assert digest(target.read_bytes()) == blob, module
                else:
                    target.write_bytes(data)
            plan = [("WeilDefect.MasterReturn.KernelCompleteness", 5),
                    ("WeilDefect.MasterReturn.MellinKernelCore", 11),
                    ("WeilDefect.MasterReturn.LogCarrierFullKernel", 6)]
            total = sum(c for _, c in plan)
            for module, count in plan:
                results += audit(module, count, None, output)
            assert len(results) == total
            print("STAGE PASS H", len(results), flush=True)
        passed = True
    finally:
        (output / "receipt.json").write_text(json.dumps({
            "stage": mode, "expected": total, "audited": results, "complete": passed
        }, indent=2, sort_keys=True) + "\n")

if __name__ == "__main__":
    main()
