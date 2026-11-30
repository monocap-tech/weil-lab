"""Bank 27 refined FFT cache custody adapter. No core-fiber execution."""
import hashlib
import json
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "refined_cache_custody"
LABELS = ("value", "constant", "harmonic_plus")
L = 262144
B = 20
BASE = "f5965a9d8cf964fe680cc7f4fc8df9023229fce5"
PINS = {
    "directed_fft.py": "417e579bc9abc0e07e53af65a77f891f1d0391c1",
    "dyadic.py": "c611b3335ec25f017a4b49af2dfc81913f8c711d",
    "clipping.jsonl": "3de19cb47e4a08a6d1fd50b4a7cba4d99e6d0a2d",
    "fft_refined.jsonl": "ac6b6e8f14146304380b74c1b789c545e887308b",
    "fft_refined_clip.jsonl": "279a0166e9ba2efac0b5a270259268e713963156",
    "clip_refined_0.jsonl": "4de6129704c1aebe9b329d87e694f06fbe4f4f13",
    "clip_refined_4.jsonl": "9c7e60c2b100191420a33e36a7c700db7819dac4",
    "clip_refined_8.jsonl": "c4ba53e495cf88fb0771ca60ecd49deef1e87379",
    "clip_refined_12.jsonl": "688227bb45eeadf3457d2e3e4110c846c6aedee5",
}
FIELDS = ("radius", "stage_radii", "centre_sha256", "max_centre_l1")

def require(ok, msg):
    if not ok:
        raise RuntimeError(msg)

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()

def canon(obj):
    return (json.dumps(obj, sort_keys=True, separators=(",", ":")) + "\n").encode()

def pinned(name):
    raw = (ROOT / name).read_bytes()
    require(blob(raw) == PINS[name], "pin: " + name)
    return raw

def rows(name):
    return [json.loads(x) for x in pinned(name).splitlines()]

def cases():
    for name in PINS:
        pinned(name)
    refs = {}
    for name, clip in (("fft_refined.jsonl", 0), ("fft_refined_clip.jsonl", -21254)):
        rr = rows(name)
        require(rr[0]["status"] == "TWIDDLES" and rr[0]["length"] == L
                and rr[0]["root_error"] == "2" and rr[0]["uniform_radius"] == "655354", name)
        require(all(x["name"] == "refined" and x["clip"] == clip for x in rr[1:]), name)
        refs[clip] = rr[1:]
    for i in (0, 4, 8, 12):
        for r in rows(f"clip_refined_{i}.jsonl"):
            require(r["name"] == "refined" and r["clip"] not in refs, "duplicate or wrong witness")
            refs[r["clip"]] = r["transforms"]
    cr = [r for r in rows("clipping.jsonl") if r["name"] == "refined"]
    require(len(cr) == 1 and len(cr[0]["rows"]) == 14, "refined clipping coverage")
    expected = [0] + [r["sign"] * (r["subcell"] + 1) for r in cr[0]["rows"]]
    require(len(refs) == len(set(expected)) == 15 and set(refs) == set(expected), "case coverage")
    for clip, rr in refs.items():
        require([r["component"] for r in rr] == list(LABELS), "component order")
        for r in rr:
            require(re.fullmatch("[a-f0-9]{64}", r["centre_sha256"]) is not None
                    and len(r["stage_radii"]) == 18 and r["stage_radii"][-1] == r["radius"]
                    and int(r["radius"]) > 0 and 0 <= int(r["max_centre_l1"]) < 2**(8*B-1),
                    "historical receipt")
    return list(refs.items())

def check_packed(raw, ref):
    require(len(raw) == 2*B*L, "packed length")
    dig = hashlib.sha256()
    max_l1 = 0
    for i in range(0, len(raw), 2*B):
        x = int.from_bytes(raw[i:i+B], "little", signed=True)
        y = int.from_bytes(raw[i+B:i+2*B], "little", signed=True)
        dig.update(f"{x},{y}\n".encode())
        max_l1 = max(max_l1, abs(x)+abs(y))
    require(dig.hexdigest() == ref["centre_sha256"], "packed centre identity")
    require(str(max_l1) == ref["max_centre_l1"], "packed max centre norm")

def verify_archive(path, clip, refs):
    names = [f"{clip}_{label}.bin" for label in LABELS]
    meta_name = f"{clip}.json"
    with zipfile.ZipFile(path) as z:
        require(len(z.namelist()) == 4 and set(z.namelist()) == set(names+[meta_name]), "archive members")
        rawmeta = z.read(meta_name)
        meta = json.loads(rawmeta)
        require(rawmeta == canon(meta), "canonical metadata")
        require(meta["name"] == "refined" and meta["clip"] == clip
                and meta["coordinate_bytes"] == B and meta["length"] == L, "archive geometry")
        require(len(meta["transforms"]) == 3, "archive component count")
        for name, rec, ref in zip(names, meta["transforms"], refs):
            require(rec["file"] == name and rec["component"] == ref["component"]
                    and all(rec[k] == ref[k] for k in FIELDS), "archive reference identity")
            raw = z.read(name)
            require(rec["bytes"] == len(raw) and rec["packed_sha256"] == sha(raw), "packed bytes")
            check_packed(raw, ref)
    return {"clip": clip, "file": path.name, "bytes": path.stat().st_size,
            "sha256": sha(path.read_bytes()), "metadata_sha256": sha(rawmeta),
            "arrays": meta["transforms"]}

def recover_one(clip, refs):
    OUT.mkdir(exist_ok=True)
    dest = OUT / f"clip_{clip}.zip"
    if dest.exists():
        return verify_archive(dest, clip, refs)
    source = pinned("directed_fft.py").decode()
    needle = "    return dict(radius=str(E),stage_radii=stages,"
    require(source.count(needle) == 1, "capture seam")
    patched = source.replace(needle, "    captured.append(data)\n"+needle)
    ns = {"__file__": str(ROOT/"directed_fft.py"), "__name__": "pinned_fft", "captured": []}
    exec(compile(patched, ns["__file__"], "exec"), ns)
    require(ns["L"] == L and ns["N"] == 665*32, "FFT geometry")
    w, T, d = ns["twiddles"]()
    require((T, d) == (655354, 2), "twiddle authentication")
    # The pinned jumps function authenticates both original refined carrier bytes.
    J = ns["jumps"]("refined", clip)
    zero = [(0,0)]*(ns["N"]+1)
    data_by_name, entries = {}, []
    for label, reals, imags, ref in zip(LABELS, (J[0],J[1],J[2]), (zero,zero,J[3]), refs):
        res = ns["fft"](reals, imags, w, T)
        require(all(res[k] == ref[k] for k in FIELDS), f"historical FFT identity {clip}:{label}")
        require(len(ns["captured"]) == 1, "capture cardinality")
        data = ns["captured"].pop()
        require(len(data) == L, "centre count")
        packed = b"".join(x.to_bytes(B,"little",signed=True)+y.to_bytes(B,"little",signed=True) for x,y in data)
        del data
        check_packed(packed, ref)
        name = f"{clip}_{label}.bin"
        data_by_name[name] = packed
        entries.append(dict(component=label, file=name, bytes=len(packed),
                            packed_sha256=sha(packed), **{k:res[k] for k in FIELDS}))
    meta = dict(name="refined", clip=clip, coordinate_bytes=B, length=L, transforms=entries)
    temp = dest.with_suffix(".tmp")
    with zipfile.ZipFile(temp, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for name, raw in [(f"{clip}.json", canon(meta)), *data_by_name.items()]:
            info = zipfile.ZipInfo(name, date_time=(1980,1,1,0,0,0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            z.writestr(info, raw)
    verify_archive(temp, clip, refs)
    temp.replace(dest)
    return verify_archive(dest, clip, refs)

def main():
    require(sys.flags.optimize == 0, "assertions required")
    cc = cases()
    require(len(sys.argv) >= 2, "mode required")
    mode = sys.argv[1]
    if mode == "plan":
        require(len(sys.argv) == 2, "plan arguments")
        source = pinned("directed_fft.py").decode()
        needle = "    return dict(radius=str(E),stage_radii=stages,"
        require(source.count(needle) == 1, "capture seam")
        compile(source.replace(needle,"    captured.append(data)\n"+needle), "pinned_fft_capture", "exec")
        compile(pinned("dyadic.py"), "pinned_dyadic", "exec")
        print(canon(dict(status="PASS_REFINED_SOURCE_PREFLIGHT", cases=[c for c,_ in cc],
                         arrays=45, core_fibers_executed=0)).decode(), end="")
    elif mode in ("pilot", "one"):
        require(len(sys.argv) == (2 if mode == "pilot" else 3), "case arguments")
        index = 0 if mode == "pilot" else int(sys.argv[2])
        require(0 <= index < len(cc), "case index")
        rec = recover_one(*cc[index])
        print(canon(dict(status="PASS_REFINED_CACHE_CASE", index=index, record=rec,
                         core_fibers_executed=0)).decode(), end="")
    elif mode in ("seal", "verify"):
        require(len(sys.argv) == 2, "seal arguments")
        archives = [verify_archive(OUT/f"clip_{clip}.zip", clip, refs) for clip,refs in cc]
        require(sum(len(a["arrays"]) for a in archives) == 45, "array total")
        require(sum(x["bytes"] for a in archives for x in a["arrays"]) == 471859200, "raw byte total")
        manifest = dict(status="PASS_REFINED_45_ARRAY_CACHE", base=BASE, pins=PINS,
                        cases=15, arrays=45, raw_bytes=471859200, archives=archives,
                        freeze=dict(M=32,BP="487/200",theta="2/5",Q=8192,K=256,Kouter=2048,h="11/3325"),
                        remaining_refined=4097, core_fibers_executed=0, no_proposition_promotion=True,
                        holds=["REFINED_RECEIVER","COUPLED_SHELL","INFINITE_TAIL","CONTINUUM_SIGN","WHOLE_BANK_PSD"])
        path = OUT/"recovery_manifest.json"
        raw = canon(manifest)
        if mode == "seal" and not path.exists():
            path.write_bytes(raw)
        require(path.read_bytes() == raw, "manifest readback")
        print(manifest["status"], flush=True)
    else:
        raise RuntimeError("unknown mode")

if __name__ == "__main__":
    main()
