"""Resumable Bank 27 coarse traversal driver and custody summarizer.

This is execution plumbing only.  It does not promote a numerical result to a
mathematical proposition and it deliberately stops before the refined grid.
"""
from __future__ import annotations

import contextlib
import hashlib
import io
import json
import sys
import time
from fractions import Fraction as F
from pathlib import Path


ROOT = Path(__file__).resolve().parent
ANCHOR_END = 348
TERMINAL_END = 4096
INITIAL_CUMULATIVE = 349
PINS = {
    "core_vector_repin.py": "376039cfe458b5e17b0300bbd34ceb00bbb8afc9",
    "core_vector_range_verify.py": "baac142d6a6416efae4e126f3c1668b2ce9f865b",
    "core_cache_repin_receipt.json": "205852f96292ef1642e9aa723f138bb86f5219be",
    "core_vector_batch_284_348_summary.json": "ad9086f15ebd108bd9782621e01372e3a5149645",
}


def require(ok: bool, message: str) -> None:
    if not ok:
        raise RuntimeError(message)


def git_blob_sha(data: bytes) -> str:
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def pin(name: str) -> bytes:
    data = (ROOT / name).read_bytes()
    require(git_blob_sha(data) == PINS[name], f"pin mismatch: {name}")
    return data


def canonical(obj: object) -> bytes:
    return (json.dumps(obj, sort_keys=True, separators=(",", ":")) + "\n").encode()


def write_or_check(path: Path, data: bytes) -> None:
    if path.exists():
        require(path.read_bytes() == data, f"readback mismatch: {path.name}")
    else:
        path.write_bytes(data)


def interval(value: list[list[str]]) -> tuple[F, F]:
    return tuple(F(int(n), int(d)) for n, d in value)  # type: ignore[return-value]


def pair(value: F) -> list[str]:
    return [str(value.numerator), str(value.denominator)]


def authenticate_anchor() -> None:
    for name in PINS:
        pin(name)
    anchor = json.loads((ROOT / "core_vector_batch_284_348_summary.json").read_bytes())
    require(anchor["status"] == "PASS_COARSE_RANGE_284_348", "anchor status")
    require(anchor["next_coarse_j"] == ANCHOR_END, "anchor cursor")
    require(anchor["cumulative_coarse"] == INITIAL_CUMULATIVE, "anchor count")


def cursor() -> int:
    authenticate_anchor()
    path = ROOT / "core_vector_bulk_cursor.json"
    if not path.exists():
        return ANCHOR_END
    state = json.loads(path.read_bytes())
    require(state["status"] in {"PASS_BULK_COARSE_CHECKPOINT", "PASS_COMPLETE_COARSE"}, "cursor status")
    value = int(state["next_coarse_j"])
    require(ANCHOR_END <= value <= TERMINAL_END, "cursor range")
    require(int(state["cumulative_coarse"]) == value + 1, "cursor cumulative count")
    require(int(state["remaining_coarse"]) == TERMINAL_END - value, "cursor remaining count")
    summary = ROOT / state["latest_summary"]
    require(summary.exists() and sha256(summary) == state["latest_summary_sha256"], "cursor summary receipt")
    return value


def run_range(lo: int, hi: int, step: int) -> None:
    require(cursor() == lo, "execution must begin at authenticated cursor")
    require(ANCHOR_END <= lo < hi <= TERMINAL_END, "execution range")
    require(1 <= step <= 16, "subrange size")
    source = ROOT / "core_vector_repin.py"
    pin("core_vector_repin.py")
    import core_vector_repin as cv

    started = time.monotonic()
    for a in range(lo, hi, step):
        b = min(a + step, hi)
        receipt = ROOT / f"core_vector_{a}_{b}.json"
        archive = ROOT / f"core_vector_rows_{a}_{b}.zip"
        if receipt.exists() or archive.exists():
            require(receipt.exists() and archive.exists(), f"partial subrange: {a}:{b}")
            record = json.loads(receipt.read_bytes())
            require(record["js"] == list(range(a, b)), f"stored range: {a}:{b}")
            require(record["archive_sha256"] == sha256(archive), f"stored archive: {a}:{b}")
            print(json.dumps({"range": [a, b], "status": "REUSED_AUTHENTICATED_OUTPUT"}), flush=True)
            continue
        sys.argv = [str(source), str(a), str(b), "--archive"]
        buffer = io.StringIO()
        with contextlib.redirect_stdout(buffer):
            cv.main()
        raw = buffer.getvalue().encode()
        record = json.loads(raw)
        require(record["js"] == list(range(a, b)), f"computed range: {a}:{b}")
        require(record["archive_sha256"] == sha256(archive), f"computed archive: {a}:{b}")
        receipt.write_bytes(raw)
        print(
            json.dumps(
                {
                    "range": [a, b],
                    "compute_seconds": record["compute_seconds"],
                    "wall_seconds": time.monotonic() - started,
                    "receipt_sha256": sha256(receipt),
                    "archive_sha256": record["archive_sha256"],
                },
                separators=(",", ":"),
            ),
            flush=True,
        )


def summarize(lo: int, hi: int, step: int) -> None:
    require(cursor() == lo, "summary must extend authenticated cursor")
    require(ANCHOR_END <= lo < hi <= TERMINAL_END, "summary range")
    require(1 <= step <= 16, "summary subrange size")
    records = []
    files: dict[str, str] = {}
    weighted = {key: [F(0), F(0)] for key in ("E", "R", "margin")}
    total_rows = total_checks = total_offbase = total_positive = 0
    min_d = min_delta = None

    for a in range(lo, hi, step):
        b = min(a + step, hi)
        names = [
            f"core_vector_{a}_{b}.json",
            f"core_vector_rows_{a}_{b}.zip",
            f"core_vector_verified_{a}_{b}.json",
        ]
        result = json.loads((ROOT / names[0]).read_bytes())
        verified = json.loads((ROOT / names[2]).read_bytes())
        count = b - a
        require(result["js"] == list(range(a, b)), f"result range: {a}:{b}")
        require([x["j"] for x in result["aggregate"]] == result["js"], f"aggregate range: {a}:{b}")
        require(verified["range"] == [a, b] and verified["platform_checks"] == "PASS", f"verification: {a}:{b}")
        require(verified["rows"] == count * 513, f"row count: {a}:{b}")
        require(verified["offbase_checks"] == count * 512, f"offbase count: {a}:{b}")
        require(verified["positive_denominators"] == count, f"denominator count: {a}:{b}")
        require(verified["exact_interval_containment_checks"] == count * 520, f"check count: {a}:{b}")
        require(verified["receipt_sha256"] == sha256(ROOT / names[0]), f"receipt: {a}:{b}")
        require(verified["archive_sha256"] == result["archive_sha256"] == sha256(ROOT / names[1]), f"archive: {a}:{b}")
        current_d = F(*map(int, verified["min_D_lower"]))
        current_delta = F(*map(int, verified["min_delta_lower"]))
        require(current_d > 0 and current_delta > 0, f"positivity: {a}:{b}")
        min_d = current_d if min_d is None else min(min_d, current_d)
        min_delta = current_delta if min_delta is None else min(min_delta, current_delta)
        for item in result["aggregate"]:
            for key in weighted:
                for side, value in enumerate(interval(item[key])):
                    weighted[key][side] += value * F(2 * 3325, 8192 * 11)
        for name in names:
            files[name] = sha256(ROOT / name)
        records.append(verified)
        total_rows += verified["rows"]
        total_checks += verified["exact_interval_containment_checks"]
        total_offbase += verified["offbase_checks"]
        total_positive += verified["positive_denominators"]

    width = weighted["margin"][1] - weighted["margin"][0]
    require(width == sum((F(*map(int, x["weighted_margin_width"])) for x in records), F(0)), "weighted width")
    status = "PASS_COMPLETE_COARSE" if hi == TERMINAL_END else "PASS_BULK_COARSE_CHECKPOINT"
    summary_name = f"core_vector_bulk_{lo}_{hi}_summary.json"
    out = {
        "status": status,
        "range": [lo, hi],
        "previous_coarse": lo + 1,
        "cumulative_coarse": hi + 1,
        "remaining_coarse": TERMINAL_END - hi,
        "remaining_refined": 4097,
        "next_coarse_j": hi,
        "rows": total_rows,
        "checks": total_checks,
        "offbase": total_offbase,
        "positive_denominators": total_positive,
        "min_D_lower": pair(min_d),
        "min_delta_lower": pair(min_delta),
        "weighted_sums": {key: [pair(x) for x in value] for key, value in weighted.items()},
        "weighted_margin_width": pair(width),
        "verification": records,
        "files": files,
        "repin_receipt_sha256": sha256(ROOT / "core_cache_repin_receipt.json"),
        "holds": [
            "REFINED_ENGINE_NOT_INSTALLED",
            "COUPLED_SHELL",
            "INFINITE_TAIL",
            "CONTINUUM_SIGN",
            "WHOLE_BANK_PSD",
            "PROPOSITION_PROMOTION",
        ],
    }
    summary_data = canonical(out)
    write_or_check(ROOT / summary_name, summary_data)
    state = {
        "status": status,
        "anchor_summary": "core_vector_batch_284_348_summary.json",
        "anchor_summary_git_blob": PINS["core_vector_batch_284_348_summary.json"],
        "latest_summary": summary_name,
        "latest_summary_sha256": hashlib.sha256(summary_data).hexdigest(),
        "next_coarse_j": hi,
        "cumulative_coarse": hi + 1,
        "remaining_coarse": TERMINAL_END - hi,
        "remaining_refined": 4097,
        "no_proposition_promotion": True,
    }
    (ROOT / "core_vector_bulk_cursor.json").write_bytes(canonical(state))
    print(status, flush=True)


def main() -> None:
    require(sys.flags.optimize == 0, "assertions disabled")
    require(len(sys.argv) >= 2, "command required")
    command = sys.argv[1]
    if command == "cursor":
        print(cursor())
        return
    require(len(sys.argv) == 5, "expected COMMAND LO HI STEP")
    lo, hi, step = map(int, sys.argv[2:])
    if command == "run":
        run_range(lo, hi, step)
    elif command == "summarize":
        summarize(lo, hi, step)
    else:
        raise RuntimeError(f"unknown command: {command}")


if __name__ == "__main__":
    main()
