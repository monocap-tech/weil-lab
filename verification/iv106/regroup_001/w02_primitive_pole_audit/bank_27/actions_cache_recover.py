"""Recovery-only custody adapter; original numerical engine unchanged."""
import hashlib, json, subprocess, sys, zipfile
from pathlib import Path

root = Path(__file__).resolve().parent
base = "51d382a8dfc25def2c27f76248d754f5fb361e06"
pins = {
    "core_chunk_regen.py": "2606b225ccc99edb0e60342c17913f73560f8c48",
    "core_regen.py": "dc8a25c58c85a56b8eb5e21611accaafa02c9f59",
    "directed_fft.py": "417e579bc9abc0e07e53af65a77f891f1d0391c1",
    "dyadic.py": "c611b3335ec25f017a4b49af2dfc81913f8c711d",
    "core_chunk_summary.json": "184d7b8dcf7e0f5b0ecb3b2ec784bf6ff80b14fb",
}
def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
def digest(raw):
    return hashlib.sha256(raw).hexdigest()
def require(condition, message):
    if not condition:
        raise RuntimeError(message)
for name, sha in pins.items():
    require(blob((root / name).read_bytes()) == sha, name)
import core_regen as prior
for name in prior.pins:
    prior.pinned(name)
original = json.loads((root / "core_chunk_summary.json").read_bytes())
manifest = original["manifest"]
require(len(manifest) == 15 and len({x[0] for x in manifest}) == 15, "manifest cases")
require(sum(len(x[2]) for x in manifest) == 45, "manifest arrays")
require([x[0] for x in manifest] == [x[0] for x in prior.tasks()], "task order")
out = root / "coarse_cache_custody"
out.mkdir(exist_ok=True)
arrays = root / "core_chunk_arrays"

def verify_archive(path, clip, entries):
    with zipfile.ZipFile(path) as z:
        expected = {e["file"] for e in entries} | {f"{clip}.json"}
        require(len(z.namelist()) == len(expected) and set(z.namelist()) == expected, "archive member set")
        meta = json.loads(z.read(f"{clip}.json"))
        require(meta["name"] == "coarse" and meta["clip"] == clip and meta["coordinate_bytes"] == 20 and meta["length"] == 262144, "metadata geometry")
        require(meta["transforms"] == entries, "metadata transform identity")
        for e in entries:
            raw = z.read(e["file"])
            require(len(raw) == e["bytes"] == 10485760 and digest(raw) == e["packed_sha256"], e["file"])
    return {"clip": clip, "file": path.name, "bytes": path.stat().st_size, "sha256": digest(path.read_bytes()), "arrays": entries}

if __name__ == "__main__":
    require(sys.flags.optimize == 0, "assertions must be enabled")
    mode = sys.argv[1]
    require(mode in ("recover", "recover-one", "seal", "verify"), "mode")
    if mode == "recover-one":
        require(len(sys.argv) == 3 and 0 <= int(sys.argv[2]) < len(manifest), "case index")
        selected = [(int(sys.argv[2]), manifest[int(sys.argv[2])])]
    else:
        require(len(sys.argv) == 2, "unexpected argument")
        selected = list(enumerate(manifest))
    records = []
    for i, (clip, original_metadata_sha, entries) in selected:
        path = out / f"clip_{clip}.zip"
        if mode in ("recover", "recover-one") and not path.exists():
            # Each case has a bounded independent output; no modification to the FFT.
            subprocess.run([sys.executable, str(root / "core_chunk_regen.py"), str(i), str(i+1)], check=True)
            meta = json.loads((arrays / f"{clip}.json").read_bytes())
            require(meta["transforms"] == entries, "historical array identities")
            require(meta["clip"] == clip and meta["name"] == "coarse" and meta["coordinate_bytes"] == 20 and meta["length"] == 262144, "metadata geometry")
            # Strip only the nonmathematical runtime duration; original summary stays unchanged.
            stable = {k: v for k, v in meta.items() if k != "seconds"}
            temp = path.with_suffix(".tmp")
            with zipfile.ZipFile(temp, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
                for name, raw in [(f"{clip}.json", (json.dumps(stable, sort_keys=True, separators=(",", ":"))+"\n").encode())] + [(e["file"], (arrays/e["file"]).read_bytes()) for e in entries]:
                    info = zipfile.ZipInfo(name, date_time=(1980,1,1,0,0,0))
                    info.compress_type = zipfile.ZIP_DEFLATED
                    info.external_attr = 0o100644 << 16
                    z.writestr(info, raw)
            verify_archive(temp, clip, entries)
            temp.replace(path)
            for e in entries:
                (arrays / e["file"]).unlink()
            (arrays / f"{clip}.json").unlink()
        record = verify_archive(path, clip, entries)
        record["historical_metadata_sha256"] = original_metadata_sha
        records.append(record)
        print(f"PASS clip={clip} arrays=3 sha256={record['sha256']}", flush=True)
    if mode == "recover-one":
        print("PASS_CASE_READY_FOR_DURABLE_COMMIT", flush=True)
        sys.exit(0)
    receipt = {"status": "PASS_45_HISTORICAL_PACKED_ARRAYS", "base": base, "original_summary_blob": pins["core_chunk_summary.json"], "cases": 15, "arrays": 45, "raw_bytes": 471859200, "archives": records, "metadata_status": "HOLD_METADATA_REPIN", "execution_status": "HOLD_TAKEOFF", "next_coarse_j": 156, "retained_certified_fibers": 157}
    raw = (json.dumps(receipt, sort_keys=True, indent=2)+"\n").encode()
    target = out / "recovery_manifest.json"
    if mode in ("recover", "seal"):
        target.write_bytes(raw)
    else:
        require(target.read_bytes() == raw, "manifest readback")
    print(receipt["status"], flush=True)
