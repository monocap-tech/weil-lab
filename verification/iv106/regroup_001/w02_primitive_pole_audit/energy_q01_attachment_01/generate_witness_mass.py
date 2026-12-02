"""Generate literal exact dyadic witness data and kernel-checked mass proofs.
No native_decide, no oracle import, no assumption of lattice/pole enclosure soundness.
Usage: python3 generate_witness_mass.py receipt.json output.lean generation.json
"""
import base64
import hashlib
import json
import math
import os
import struct
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

DEN = 2**87
PREFIX = "neutralIV106W02QAC_"
PINS = {
    "coarse": (
        "297fba324d16560980e7224249d94868313afba3",
        "74908d19ccb71c3d752798958bda14b7708f3c396347037ae7b972d7cb9b5797",
        "970de7940eeead9abbcedbd97dce632495f782d9",
        "56ffeea6bfc18e76e58c52f6c2c68495d5f70898225b16e04c75530b932a3246"),
    "refined": (
        "0f03d1d21a2def4c987c981a27f479876015bc40",
        "e2d8f12d5b8a2cb8bc118f7b0f613cb2aac2d27748c0a9c4daa9d81749fbe6a3",
        "effe9a7df9ea4ba09226494231a8a0dfc29b2227",
        "dbdd5aaafe1cbd51a3082edd3dd115e411fa086aa1eea4172832864fb58a0ae0"),
}
LIMITS = {"A": 83959, "B": 32, "C": 3, "D": 3445, "Q": 18}

def fetch_blob(sha):
    try:
        b = subprocess.check_output(["git", "cat-file", "blob", sha],
                                    stderr=subprocess.DEVNULL)
    except subprocess.CalledProcessError:
        response = subprocess.check_output(
            ["gh", "api", "repos/" + os.environ["GITHUB_REPOSITORY"] +
             "/git/blobs/" + sha, "--jq", ".content"])
        b = base64.b64decode(b"".join(response.split()), validate=True)
    assert hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest() == sha
    return b

def decode(sha, rawsha, length):
    txt = b"".join(fetch_blob(sha).split())
    raw = base64.b64decode(txt, validate=True)
    assert base64.b64encode(raw) == txt
    assert hashlib.sha256(raw).hexdigest() == rawsha and len(raw) == 8*length
    out = []
    for (v,) in struct.iter_unpack("<d", raw):
        assert math.isfinite(v)
        # Fraction(float) is the exact rational value of that binary64 bit pattern.
        x = Fraction(v)*DEN
        assert x.denominator == 1
        out.append(x.numerator)
    return out

def literal(xs):
    return "[" + ", ".join(literal(x) if isinstance(x, list) else str(x)
                           for x in xs) + "]"

def chunks(xs, n):
    return [xs[i:i+n] for i in range(0, len(xs), n)]

def emit_data(lines, witness, key, xs):
    # Each reduction proof remains bounded to a small literal block.
    block_size = 8 if key == "Q" else 64
    typ = "List (List ℤ)" if key == "Q" else "List ℤ"
    checker = PREFIX + ("rowsCheck" if key == "Q" else "check")
    append = PREFIX + ("rows_append" if key == "Q" else "check_append")
    base = witness + "_" + key
    data = PREFIX + base + "data"
    parts, proofs = [], []
    for j, part in enumerate(chunks(xs, block_size)):
        n = base + "_block_" + str(j)
        h = n + "_ok"
        parts.append(n)
        proofs.append(h)
        lines.append("private def " + n + " : " + typ + " := " + literal(part))
        lines.append("private theorem " + h + " : " + checker + " " +
                     str(DEN) + " " + str(LIMITS[key]) + " " + n + " = true := by decide")
    lines.append("def " + data + " : " + typ + " := " + " ++ ".join(parts))
    check = base + "_checked"
    lines.append("private theorem " + check + " : " + checker + " " +
                 str(DEN) + " " + str(LIMITS[key]) + " " + data + " = true := by")
    lines.append("  simp only [" + ", ".join([data, append] + proofs +
                                             ["Bool.true_and", "Bool.and_true"]) + "]")
    return data, check, len(parts)

def main():
    receipt_path, lean_path, generation_path = map(Path, sys.argv[1:])
    raw_receipt = receipt_path.read_bytes()
    assert hashlib.sha1(b"blob " + str(len(raw_receipt)).encode() + b"\0" +
                        raw_receipt).hexdigest() == "d93a931673dfcb08cb3c3c15282121adba167078"
    r = json.loads(raw_receipt)
    assert r["energyRun"] == 46804650289
    assert r["receipt"]["status"] == "PASS_EXTERNAL_FINITE_ENERGY_BOTH"
    assert r["receipt"]["nativeAttachment"] is False
    assert r["receipt"]["scale"] == str(10**40)
    rows = {x["name"]: x for x in r["receipt"]["energyRows"]}
    lines = [
        "import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01Attach",
        "import Mathlib.Tactic",
        "",
        "namespace WeilDefect",
        "noncomputable section",
        "set_option maxRecDepth 16384",
        "set_option maxHeartbeats 8000000",
        "",
        "-- Generated from authenticated binary64 bytes, interpreted as exact dyadic reals.",
        "-- Energy enclosure hypotheses below remain explicit.",
    ]
    audited, meta = [], []
    for name, (qblob, qhash, zblob, zhash) in PINS.items():
        q, z = decode(qblob, qhash, 665*31), decode(zblob, zhash, 665*4)
        Q = []
        for i in range(665):
            row = q[31*i:31*(i+1)]
            row.append(-sum(row))
            assert len(row) == 32 and sum(row) == 0
            Q.append(row)
        data = {k: z[i*665:(i+1)*665] for i, k in enumerate("ABCD")}
        data["Q"] = Q
        maxes = {k: max(abs(v) for v in (sum(xs, []) if k == "Q" else xs))
                 for k, xs in data.items()}
        assert all(m*1000000 <= LIMITS[k]*DEN for k, m in maxes.items())
        assert rows[name]["rawHashes"] == [qhash, zhash]
        refs, checks, sizes = {}, {}, {}
        for k, xs in data.items():
            refs[k], checks[k], sizes[k] = emit_data(lines, name, k, xs)
        funs = {k: PREFIX + name + "_" + k for k in data}
        for k, fn in funs.items():
            if k == "Q":
                lines.append("def " + fn + " : neutralIV106W02M32Index → ℝ :=")
                lines.append("  " + PREFIX + "contrast " + str(DEN) + " " + refs[k])
            else:
                lines.append("def " + fn + " : Fin 665 → ℝ :=")
                lines.append("  " + PREFIX + "parent " + str(DEN) + " " + refs[k])
        args = " ".join(funs[k] for k in "ABCDQ")
        profile = "(neutralIV106W02M32L2 " + args + ")"
        mass = PREFIX + name + "_mass"
        lattice = PREFIX + name + "_latticeLower"
        pole = PREFIX + name + "_poleLower"
        threshold = PREFIX + name + "_threshold"
        positive = PREFIX + name + "_positive_of_bounds"
        lines += [
            "theorem " + mass + " :",
            "    neutralIV106W02EMS_mass (11/10) " + profile + " ≤ 22/5 := ",
            "  " + PREFIX + "integer_mass " + str(DEN) + " " +
            " ".join(refs[k] for k in "ABCDQ") + " (by norm_num) " +
            " ".join(checks[k] for k in "ABCDQ"),
            "def " + lattice + " : ℝ := (" + rows[name]["lattice"][0] + ":ℝ)/10^40",
            "def " + pole + " : ℝ := (" + rows[name]["pole"][0] + ":ℝ)/10^40",
            "theorem " + threshold + " : (1:ℝ)/10^25 ≤ " + lattice + "+" + pole + " := by",
            "  norm_num [" + lattice + "," + pole + "]",
            "theorem " + positive + "",
            "    (hl : " + lattice + " ≤ neutralIV106W02QTL_finite " + profile + ")",
            "    (hp : " + pole + " ≤ " + PREFIX + "pole " + profile + ") :",
            "    0 < neutralIV106W02EMO_form " + args + " :=",
            "  " + PREFIX + "receive_bounds " + args + " " + lattice + " " + pole +
            " " + mass + " hl hp " + threshold,
            "",
        ]
        audited += [mass, threshold, positive]
        nums = z + [v for row in Q for v in row]
        numhash = hashlib.sha256(("".join(str(v)+"\n" for v in nums)).encode()).hexdigest()
        meta.append({"name": name, "rawHashes": [qhash, zhash], "denominator": str(DEN),
                     "parentCount": 665, "contrastCount": 21280, "neutralCells": 665,
                     "numeratorSha256": numhash, "absoluteMaxNumerators": {k:str(v) for k,v in maxes.items()},
                     "limitsMillion": LIMITS, "blockCounts": sizes, "lowerEndpointUnits":
                     [rows[name]["lattice"][0], rows[name]["pole"][0]]})
    lines += ["#print axioms "+n for n in audited]
    lines += ["end", "end WeilDefect", ""]
    lean_path.write_text("\n".join(lines))
    generation_path.write_text(json.dumps({
        "status": "PASS_AUTHENTICATED_GENERATION_NOT_NATIVE_VERIFICATION",
        "generatedSha256": hashlib.sha256(lean_path.read_bytes()).hexdigest(),
        "witnesses": meta, "expectedNames": audited,
        "finiteLatticeSoundnessProved": False, "poleSoundnessProved": False,
        "noUnconditionalPositiveClaim": True
    }, indent=2)+"\n")
    print("PASS_AUTHENTICATED_DYADIC_GENERATION", len(lines), len(audited), flush=True)

if __name__ == "__main__":
    main()
