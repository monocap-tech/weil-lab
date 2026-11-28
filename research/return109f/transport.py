#!/usr/bin/env python3
"""Authenticated transport adapter for the unchanged F6R generator."""
import hashlib, importlib.util, json, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parent
CANONICAL = "88a7953a88da6cf189cdf12937f05f8f0dbf498e"
BUNDLES = {
    "bundle-1.json": "56c11b37be54eb07c22de3282cae1c0f6135494d",
    "bundle-2.json": "ec8c991bc061da15f9b37ce5c2d3a27a3f14149c",
    "bundle-3.json": "7495ef8ef398f2c9d1d03f8129079cace7892f9e",
}
SCRIPTS = {
    "prepare_f_assembly.py": "6246c8354e9821cb9c9069e0ba57d6ca8fe9037c",
    "audit_f_stage.py": "cb6a6841cc4924025c0c9dcd228fec629270ffe0",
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
    plan_bytes = read(ROOT, plan_key, "baf7eb45362f3fad9051d90108d8ad14b41ceb0e")
    sys.argv = ["prepare_f_assembly.py", str(base), str(ROOT), str(out)]
    gen.main()
    assert used == set(files), sorted(set(files)-used)
    plan.write_bytes(plan_bytes)
    print("RETURN109-F transport PASS: 20 exact canonical inputs; original generator unchanged")

if __name__ == "__main__":
    main()
