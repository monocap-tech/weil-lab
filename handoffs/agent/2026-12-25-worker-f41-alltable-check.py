#!/usr/bin/env python3
"""F41 residual-slot receipt check (source-only, no Lean, no network).

Usage: python3 -I 2026-12-25-worker-f41-alltable-check.py <weil-lab git clone> <output.json>

Reads only pinned git objects of monocap-tech/weil-lab (the clone may be partial;
git fetches blobs on demand). For each of the 4508 NF690 bank slots outside
nf690CombinedCertifiedSlots it checks:
  1. which theorem the generated universal dispatch (NF618 terminal EC dispatch
     source, run 46281718966) cites for that slot;
  2. that the git-custodied evidence ZIP of the producing run hashes to both its
     artifact metadata digest and the evidence_sha256 in the NF618 Batch39 slot ledger;
  3. that the theorem's source text is exactly
     neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank i);
  4. that the run's printed '#print axioms' line for it is exactly
     [propext, Classical.choice, Quot.sound], and that no log member mentions sorryAx.
It admits nothing and writes only <output.json>.
"""
import hashlib, io, json, re, subprocess, sys, zipfile, collections

REPO = sys.argv[1]
OUT = sys.argv[2]

LEDGER_BLOB = "a49e92b7c7b4b0e5189899e3dc9409e55875d3de"      # notes/provisional/NF618CertifiedSlotLedgerBatch39.json
DISPATCH_COMMIT = "76021d4312ce9cd6377fa486eda12dfbad4c7179"   # research/nf618-terminal-ec-dispatch-source
DISPATCH_ZIP = "custody/run_46281718966-attempt_1/dispatch-source.zip"
DISPATCH_ZIP_SHA256 = "d2add3e0a93dacfdaebf1f48978609e2818d4a57a332e91adc850c1b262eb5db"
HIST_COMMIT = "847140156d9604cfa696b65702c0910ad7217f42"       # custody/nf618-w02-historical-recovery
HIST_DIR = "custody/run_46076027949-attempt_1"
W02 = {  # batch -> custody commit on formalization/nf618-w02-batchNN
    25: "a20adb3e19e8f6a1d351583eaedabf884cbc0096", 26: "2b6ddd95a7720df705cdb5070466b26457c68f3f",
    27: "2104f13e7ae727eb74c8d0264d15527435cac56b", 28: "448057a0fcc0a83894b1cabe7e21b2a4280eb10e",
    29: "bf4095e74cd2626a5b1b2a2759b4a63da283dc8c", 30: "8d6f26feb386c87b3dc689186e9a22c3f0d20ccf",
    31: "f463d1121f1138a9c394679a79aaeabc176e6460", 32: "4720a75190865bf1d9f66f1dba33af71e4239cf5",
    33: "e64ed986fad961fbcaeaf8e82596fb9cae60fa34", 34: "0fe4f0db195aa1d97a90d331ef2bb9c8ec288cdf",
    35: "26487cce137581dd2c1f8b20602669696d0f26b7", 36: "92b9cb39a08ac697fb648504d5b4212b8a7bd3bc",
    37: "92e0995e5378efe4c40ce891145e63d6d2c4dc3b", 38: "aa7af86f059bc02b9042e1d7957c9a2b0c3a8b18",
    39: "a18c92c277f9e9be99f363c81aec8eb65c76dabe",
}
STD = frozenset({"propext", "Classical.choice", "Quot.sound"})
BANK = 7835

def git(*a):
    return subprocess.run(["git", "-C", REPO, *a], check=True, capture_output=True).stdout

sha = lambda b: hashlib.sha256(b).hexdigest()
ledger = json.loads(git("cat-file", "blob", LEDGER_BLOB))
assert ledger["certified_tables"] == BANK and ledger["residual_tables"] == 0
assert [s["index"] for s in ledger["slots"]] == list(range(BANK))
group_of = {s["index"]: s["certified_group"] for s in ledger["slots"]}
groups = {g["group"]: g for g in ledger["groups"]}

# 1. dispatch: slot -> cited theorem
dz = git("show", f"{DISPATCH_COMMIT}:{DISPATCH_ZIP}")
assert sha(dz) == DISPATCH_ZIP_SHA256
dzip = zipfile.ZipFile(io.BytesIO(dz))
rx = re.compile(r"theorem nf618TerminalRange(\d{4})_(\d{4}) \(i : ℕ\).*?:= by\n  have h : .*? := by omega\n"
                r"  rcases h with [^\n]*\n(.*?)(?=\ntheorem |\nend WeilDefect)", re.S)
cited = {}
for n in dzip.namelist():
    if not n.startswith("Block"):
        continue
    for m in rx.finditer(dzip.read(n).decode()):
        lo, hi = int(m[1]), int(m[2])
        cases = re.split(r"\n  · ", "\n" + m[3])[1:]
        assert len(cases) == hi - lo
        for k, c in enumerate(cases):
            i = lo + k
            assert i not in cited
            if c.startswith("exact nf690CombinedCertifiedSound"):
                cited[i] = None
            else:
                mm = re.fullmatch(r"exact WeilDefect\.(\w+)\s*", c)
                assert mm, (n, i)
                cited[i] = mm[1]
assert sorted(cited) == list(range(BANK))
residual = sorted(i for i, t in cited.items() if t is not None)
assert all((group_of[i] == "combined") == (cited[i] is None) for i in range(BANK))

# 2. custodied evidence ZIPs
zips = {}
def add(raw, meta, where):
    h = sha(raw)
    assert meta["digest"] == "sha256:" + h, where
    zips[h] = (zipfile.ZipFile(io.BytesIO(raw)), meta, where)
for d in git("ls-tree", "--name-only", f"{HIST_COMMIT}:{HIST_DIR}/").decode().split():
    if d.endswith(".json"):
        continue
    parts = sorted(p for p in git("ls-tree", "--name-only", f"{HIST_COMMIT}:{HIST_DIR}/{d}/").decode().split()
                   if re.fullmatch(r"part\d+\.bin", p))
    raw = b"".join(git("cat-file", "blob", f"{HIST_COMMIT}:{HIST_DIR}/{d}/{p}") for p in parts)
    add(raw, json.loads(git("show", f"{HIST_COMMIT}:{HIST_DIR}/{d}/metadata.json")), f"{HIST_COMMIT}:{HIST_DIR}/{d}")
for b, c in W02.items():
    for r in git("ls-tree", "--name-only", f"{c}:custody/").decode().split():
        add(git("show", f"{c}:custody/{r}/evidence.zip"), json.loads(git("show", f"{c}:custody/{r}/metadata.json")),
            f"{c}:custody/{r}/evidence.zip")

AX = re.compile(r"'(WeilDefect\.[\w.]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")
ST = re.compile(r"theorem (nf618\w*Concrete)\s*:\s*(.*?)\s*:=", re.S)
statements = collections.defaultdict(set)
for z, _, _ in zips.values():
    for n in z.namelist():
        if n.endswith(".lean"):
            for m in ST.finditer(z.read(n).decode("utf-8", "replace")):
                statements[m[1]].add(" ".join(m[2].split()))

gout = {}
for name in sorted({group_of[i] for i in residual}):
    g = groups[name]
    z, meta, where = zips[g["evidence_sha256"]]
    assert meta["workflow_run"]["id"] == g["run"]
    ax, sorry, logs = {}, 0, []
    for n in z.namelist():
        if n.endswith((".log", ".txt")):
            t = z.read(n).decode("utf-8", "replace")
            sorry += t.count("sorryAx")
            for m in AX.finditer(t):
                ax.setdefault(m[1], set()).add((n, frozenset(x.strip() for x in (m[2] or "").split(",") if x.strip())))
                logs.append(n)
    gout[name] = dict(run=g["run"], artifact=meta["id"], head_branch=meta["workflow_run"]["head_branch"],
                      head_sha=meta["workflow_run"]["head_sha"], evidence_sha256=g["evidence_sha256"],
                      custody_location=where, sorryAx_occurrences=sorry, axiom_logs=sorted(set(logs)), _ax=ax)

slots, stat = {}, collections.Counter()
for i in residual:
    th, name = cited[i], group_of[i]
    lines = gout[name]["_ax"].get("WeilDefect." + th, set())
    exp = f"neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank {i})"
    ok_stmt = statements.get(th) == {exp}
    ok_ax = bool(lines) and all(s == STD for _, s in lines)
    ok = ok_stmt and ok_ax and gout[name]["sorryAx_occurrences"] == 0
    stat["cited_standard" if ok else "not_citable"] += 1
    slots[str(i)] = [th, name, sorted({n for n, _ in lines})[0] if lines else None, ok]
for g in gout.values():
    g.pop("_ax")
res = dict(schema="weil-lab-f41-residual-receipt-check-v1", bank_tables=BANK, combined=BANK - len(residual),
           residual=len(residual), summary=dict(stat), ledger_blob=LEDGER_BLOB,
           dispatch=dict(commit=DISPATCH_COMMIT, zip=DISPATCH_ZIP, sha256=DISPATCH_ZIP_SHA256),
           groups=gout, slots_fields=["theorem", "group", "axiom_log_member", "cited_standard"], slots=slots)
open(OUT, "w").write(json.dumps(res, indent=1, sort_keys=True) + "\n")
print("F41 residual receipts", dict(stat), "of", len(residual))
