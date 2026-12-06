#!/usr/bin/env python3
"""Dormant Q01 focused development preflight; no Lean or production invocation.

Inputs: already assembled research tree from the exact prior witness source
recipe, candidate repository checkout, three original predecessor ZIPs, and
an empty evidence directory. Fail closed on source collisions or pin drift.
Do not restore standalone .olean files as a substitute for Lake's build state.
"""
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import zipfile

ROOT = "verification/iv106/regroup_001/w02_primitive_pole_audit"
ARITH = "WeilDefect/Arithmetic/"
MODULE = "ActualZetaIV106W02EnergyQ01FixedWitnessAdapter"
PREFIX = "neutralIV106W02QFX_"
NAMES = [PREFIX + s for s in (
    "rescale", "parent_physical", "contrast_physical", "parent_link",
    "contrast_link", "coarse", "refined")]
BASE = "018f7e59f4129ce521cd3ae86d1afd59d3b64b5f"

def sha(b):
    return hashlib.sha256(b).hexdigest()

def blob(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def require(ok, label):
    if not ok:
        raise RuntimeError(label)

def archive(path, digest):
    require(sha(path.read_bytes()) == digest, str(path))
    z = zipfile.ZipFile(path)
    require(z.testzip() is None, "ZIP CRC: " + str(path))
    require(len(z.namelist()) == len(set(z.namelist())), "duplicate ZIP members")
    return z

def read_json(z, name):
    return json.loads(z.read(name))

def main():
    research, candidate, witness_zip, fft_zip, carrier_zip, evidence = (
        pathlib.Path(x).resolve() for x in sys.argv[1:])
    require(subprocess.check_output(["git", "-C", str(research), "rev-parse", "HEAD"],
                                    text=True).strip() == BASE, "research base")
    require(not evidence.exists() or not any(evidence.iterdir()), "evidence not empty")
    evidence.mkdir(parents=True, exist_ok=True)
    w = archive(witness_zip, "0f7b815d3e6412ced56c2f9cdbb56b9bde55273e2d4697832c628fdf8478f48c")
    f = archive(fft_zip, "1033f44e9d1030e5fbbf6e54174b7aaa323181d2683bbf0055bd36b9037dafac")
    c = archive(carrier_zip, "6529db7a67ccf52ee54055da3ead2a0f7fbcbdfd8928f20d2747f0741f7b876b")
    for name in ("lake-manifest.json", "lean-version.txt"):
        require(w.read(name) == f.read(name) == c.read(name), "archive environment " + name)
    require((research/"lean-toolchain").read_bytes() == f.read("lean-toolchain"), "toolchain")
    require((research/"lake-manifest.json").read_bytes() == w.read("lake-manifest.json"), "Lake manifest")
    wm = read_json(w, "source_manifest.json")
    cm = read_json(c, "historical_assembly/source_manifest.json")
    wp = {x["dest"]: x["sha"] for x in wm["files"]}
    cp = {x["dest"]: x["sha"] for x in cm["files"]}
    require(wp == cp and len(wp) == 138, "historical overlay pin compatibility")
    require(wm["research"] == cm["research"], "historical research pins")
    # The predecessor source assembly is a prerequisite, not a new proof run.
    for path, pin in (wp | wm["research"]["base_pins"]).items():
        require(blob((research/path).read_bytes()) == pin, "historical overlay " + path)
    sources = {}
    def stage(path, b, pin):
        require(blob(b) == pin, "source pin " + path)
        require(path not in sources or sources[path] == b, "planned source collision " + path)
        dst = research/path
        require(not dst.exists() or dst.read_bytes() == b, "research source collision " + path)
        sources[path] = b
    # Use original, already-native-audited witness source, not regeneration.
    for name in w.namelist():
        if not name.endswith(".lean") or name.endswith("audit.lean"):
            continue
        b = w.read(name)
        if name.startswith("qwitness/"):
            require(sha(b) == "a7210597b860f7d9a3491d1735aa4c3333fa6bfeda38ae1775b8bfc48b83f129",
                    "generated witness identity")
        stage(ARITH + pathlib.Path(name).name, b, blob(b))
    fp = read_json(f, "reachable_project_sources.json")
    for path, pin in fp.items():
        name = pathlib.Path(path).name
        if name in f.namelist():
            stage(path, f.read(name), pin)
        elif (research/path).exists():
            require(blob((research/path).read_bytes()) == pin, "FFT base pin " + path)
        else:
            matches = list((candidate/ROOT).glob("energy_q01_soundness_*/"+name))
            good = [p.read_bytes() for p in matches if blob(p.read_bytes()) == pin]
            require(len(good) == 1, "FFT source recovery " + path)
            stage(path, good[0], pin)
    name = "ActualZetaIV106W02EnergyQ01CarrierDFT.lean"
    stage(ARITH + name, c.read(name), "69b035af898e0521b4600f714861b0dd5c15b5fc")
    name = "ActualZetaIV106W02EnergyQ01FourierAssembly.lean"
    stage(ARITH + name, (candidate/ROOT/"energy_q01_soundness_06"/name).read_bytes(),
          "37484ea7e493635502c1c3e8c0669ada03587e27")
    b = (candidate/ROOT/"energy_q01_global_fft_cpass"/(MODULE+".lean")).read_bytes()
    stage(ARITH+MODULE+".lean", b, "e0d82309b21e2b512c24a81ebf013cebc84a8041")
    require(re.findall(r"^#print axioms (\w+)\s*$", b.decode(), re.M) == NAMES,
            "adapter audit names")
    require(not re.search(r"\b(sorry|admit|axiom|native_decide)\b", b.decode()),
            "forbidden adapter source token")
    allowed = (set(read_json(w,"qwitness/reachable_project_sources.json"))
               | set(fp) | set(read_json(c,"reachable_project_sources.json")))
    require(len(allowed) == 537, "prior closure union")
    allowed.add(ARITH+MODULE+".lean")
    # Check the explicit project-import closure before writing any overlay.
    seen = {}
    pending = [ARITH+MODULE+".lean"]
    while pending:
        path = pending.pop()
        if path in seen:
            continue
        require(path in allowed, "unexpected project import " + path)
        src = sources[path] if path in sources else (research/path).read_bytes()
        seen[path] = blob(src)
        pending.extend(i.replace(".", "/")+".lean" for i in re.findall(
            r"^\s*import\s+(WeilDefect\.[\w.]+)", src.decode(), re.M))
    for path, data in sources.items():
        dst = research/path
        if not dst.exists():
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes(data)
    (evidence/"reachable_project_sources.json").write_text(json.dumps(seen, sort_keys=True, indent=2)+"\n")
    (evidence/"expected_names.json").write_text(json.dumps(NAMES, indent=2)+"\n")
    (evidence/"audit.lean").write_text("import WeilDefect.Arithmetic."+MODULE+"\n"+
        "\n".join("#print axioms WeilDefect."+n for n in NAMES)+"\n")
    (evidence/(MODULE+".lean")).write_bytes(b)
    print("PASS_STATIC_SOURCE_PREFLIGHT", len(seen), len(NAMES))

if __name__ == "__main__":
    main()
