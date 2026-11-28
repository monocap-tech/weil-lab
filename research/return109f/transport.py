#!/usr/bin/env python3
"""Authenticated transport adapter for the unchanged F6R generator."""
import hashlib, importlib.util, json, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parent
CANONICAL = "fd8db59cd9af3c80b6e686e0a692e5eeeac803d7"
BUNDLES = {
    "bundle-1.json": "7203b166722e714709190f1a42374396652af1bd",
    "bundle-2.json": "1c34e009d3943e16564cf1a2211aef34c5f8f000",
    "bundle-3.json": "4ebd97de670ea154051b046018e5cc1d920c1694",
}
SCRIPTS = {
    "prepare_f_assembly.py": "f35622474ecb4fb55ad25b293f19078a1d663a71",
    "audit_f_stage.py": "b4043c184fc29b68d0a991cec19c8857ea7c90d4",
    "test_f6r.py": "73fe3934d514f970380b364c0086d5dc6945ea8b",
}
def digest(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def verified_files(root):
    files = {}
    for name, sha in BUNDLES.items():
        raw = (root / name).read_bytes()
        assert digest(raw) == sha, name
        obj = json.loads(raw)
        assert obj["canonical"] == CANONICAL
        for path, entry in obj["files"].items():
            assert path not in files, path
            b = entry["content"].encode("utf-8")
            assert digest(b) == entry["blob"], path
            files[path] = b
    assert len(files) == 20
    for name, sha in SCRIPTS.items():
        assert digest((root / name).read_bytes()) == sha, name
    return files

def main():
    if not __debug__:
        raise RuntimeError("verification requires assertions enabled")
    assert len(sys.argv) == 4, "usage: transport.py BASE_ASSEMBLER OUTPUT PLAN_OUTPUT"
    base, out, plan = map(pathlib.Path, sys.argv[1:])
    files = verified_files(ROOT)
    spec = importlib.util.spec_from_file_location("pinned_generator", ROOT / "prepare_f_assembly.py")
    gen = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gen)
    assert gen.CANONICAL == CANONICAL
    used = set()
    def read(c, p, sha):
        key = str(p)
        assert key in files and key not in used, key
        b = files[key]
        assert digest(b) == sha, key
        used.add(key)
        return b
    gen.read = read
    plan_key = "research/master-return-109f/F6_STAGED_AUDIT.json"
    plan_bytes = read(ROOT, plan_key, "5af0f787904ccdb4140b0879b5369b3250174057")
    sys.argv = ["prepare_f_assembly.py", str(base), str(ROOT), str(out)]
    gen.main()
    assert used == set(files), sorted(set(files)-used)
    plan.write_bytes(plan_bytes)
    print("RETURN109-F transport PASS: 20 exact canonical inputs; original generator unchanged")

if __name__ == "__main__":
    main()
