#!/usr/bin/env python3
"""Strict named audit of the RETURN109-G candidates in an assembled F checkout.
Usage: python3 audit_g.py SOURCE_DIR EVIDENCE_DIR
Sources are copied from canonical-return (G repair 1) and pinned by blob.
"""
import hashlib, json, pathlib, re, subprocess, sys

MODULES = [
    ("LogCarrierGammaRemainderBound", "ea0d7f49921f7f14602d60e5b978bcfbc8695f2c", 9),
    ("LogCarrierCompactFactor", "3b983aaa1507b552309e8dd28e2970d101e59ef7", 24),
]
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}

def digest(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def main():
    if not __debug__:
        raise RuntimeError("verification requires assertions enabled")
    assert len(sys.argv) == 3, __doc__
    source, output = map(pathlib.Path, sys.argv[1:])
    output.mkdir(parents=True, exist_ok=False)
    for module, blob, _ in MODULES:
        data = (source / (module + ".lean")).read_bytes()
        assert digest(data) == blob, module
        target = pathlib.Path("WeilDefect/MasterReturn") / (module + ".lean")
        assert not target.exists(), target
        target.write_bytes(data)
    results, passed = [], False
    total = sum(count for _, _, count in MODULES)
    try:
        for module, blob, count in MODULES:
            full = "WeilDefect.MasterReturn." + module
            path = pathlib.Path("WeilDefect/MasterReturn") / (module + ".lean")
            text = path.read_text()
            names = re.findall(r"^#print axioms (\S+)$", text, re.M)
            declared = re.findall(r"^theorem (\w+)", text, re.M)
            assert names == [full + "." + n for n in declared], module
            assert len(names) == count == len(set(names)), module
            for suffix, cmd in [
                ("build", ["lake", "build", full]),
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
            for name in names:
                found = re.findall(r"'" + re.escape(name) + r"' depends on axioms: \[([^\]]*)\]", log)
                none = log.count("'" + name + "' does not depend on any axioms")
                assert len(found) + none == 1, (name, "missing or duplicate audit")
                axioms = {x.strip() for x in found[0].split(",") if x.strip()} if found else set()
                assert axioms <= ALLOWED, (name, sorted(axioms - ALLOWED))
                results.append({"name": name, "axioms": sorted(axioms)})
                print("NAMED", name, sorted(axioms), flush=True)
            print("MODULE PASS", module, count, flush=True)
        assert len(results) == total
        passed = True
        print("STAGE PASS G1-G2", len(results), flush=True)
    finally:
        (output / "receipt.json").write_text(json.dumps({
            "stage": "G1-G2", "expected": total, "audited": results, "complete": passed
        }, indent=2, sort_keys=True) + "\n")

if __name__ == "__main__":
    main()
