#!/usr/bin/env python3
"""Fail-closed NF707 input object restore, after original source restore."""
import hashlib, json, platform, subprocess, sys, tarfile, zipfile
from pathlib import Path, PurePosixPath
archive=Path(sys.argv[1])
def sha(p):
    with p.open("rb") as f: return hashlib.file_digest(f,"sha256").hexdigest()
def digest(b): return hashlib.sha256(b).hexdigest()
assert sha(archive)=="da9b0d3bea1fbe76f77b1116a9812e352a36592d229d2b38ebd4a1c1141fb132"
with zipfile.ZipFile(archive) as z:
    assert len(z.namelist())==len(set(z.namelist()))==4
    assert z.testzip() is None
    b=json.loads(z.read("nf707-input-binding.json"))
    assert b["schema"]=="NF707-compiled-input-binding-v1"
    expected={f"WeilDefect/Generated/NF702Inputs/{n}.lean" for n in ["Data"]+[f"Rows{i:03d}" for i in range(0,242,4)]}
    assert set(b["input_sources"])==expected and len(expected)==62
    assert all(sha(Path(k))==v for k,v in b["input_sources"].items())
    bank=b["bank_source_environment"]
    assert bank["schema"]=="NF697-compiled-bank-binding-v1"
    assert digest(json.dumps({k:v for k,v in bank.items() if k!="fingerprint"},sort_keys=True,separators=(",",":")).encode())==bank["fingerprint"]
    def cmd(*a): return subprocess.check_output(a,text=True).strip()
    actual={"lean":cmd("lean","--version"),"lake":cmd("lake","--version"),"machine":platform.machine(),"os":platform.system(),"mathlib":cmd("git","-C",".lake/packages/mathlib","rev-parse","HEAD")}
    assert actual==bank["environment"],(actual,bank["environment"])
    available={k:v for k,v in bank["files"].items() if Path(k).is_file()}
    assert all(sha(Path(k))==v for k,v in available.items())
    with z.open("nf707-input-build.tar.gz") as f:
        assert hashlib.file_digest(f,"sha256").hexdigest()==b["compiled_tar_sha256"]
    with tarfile.open(fileobj=z.open("nf707-input-build.tar.gz"),mode="r:gz") as t:
        members=t.getmembers()
        assert len(members)==len({m.name for m in members})==498
        for m in members:
            p=PurePosixPath(m.name)
            assert not p.is_absolute() and ".." not in p.parts
            assert p.parts[:2]==(".lake","build")
            assert m.isfile() or m.isdir()
            if m.isfile():
                assert p.parts[:5] in [(".lake","build","ir","WeilDefect","Generated"),(".lake","build","lib","lean","WeilDefect")]
                assert "NF702Inputs" in p.parts
                assert not Path(m.name).exists(),m.name
        t.extractall(".",filter="data")
    receipt={"archive_sha256":sha(archive),"binding_sha256":digest(z.read("nf707-input-binding.json")),"input_manifest_sha256":b["input_manifest_sha256"],"environment":actual,"available_bound_sources":len(available),"members":len(members),"admission":False}
Path("p07c-input-reuse.json").write_text(json.dumps(receipt,indent=2,sort_keys=True)+"\n")
print("NF707 source/environment-bound input restore complete")
