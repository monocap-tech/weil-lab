"""Independent C27.06 shell shards with authenticated, resumable evidence packages."""
import argparse
import contextlib
import hashlib
import io
import json
import os
import shutil
import subprocess
import sys
import time
import zipfile
from fractions import Fraction as F
from pathlib import Path

if hasattr(sys, "set_int_max_str_digits"):
    sys.set_int_max_str_digits(0)

ROOT = Path(__file__).resolve().parent
SOURCE_COMMIT = "816d2766f20db5af08506755e528a90345d409d2"
FROZEN_COMMIT = "2ed470abe0a76ce081f6342409ce6b03d4a14bb4"
SHARD_WIDTH = (508, 508, 508, 508, 508, 508, 507, 507)
BOUNDS = (34, 542, 1050, 1558, 2066, 2574, 3082, 3589, 4096)
PINS = {
    "finite_core_consolidation.json": "17d992136d049db8f72f81fc6124fb0c997ea1b2",
    "coarse_recovery_summary.json": "69b186abd2ac278cc3406485ff17bd406c248fc5",
    "core_vector_bulk_cursor.json": "132077f68927dbd995e842f69bc3a692cfa80e62",
    "refined_core_bulk_cursor.json": "514e46344190812b6575743935162c0fda506d86",
    "coupled_shell_pilot_summary.json": "e4ac18125634e2906add4c104d34848aaa6258fc",
    "coupled_shell_rows.py": "fba7fb7d82804d409defff5bec9d241b4f005527",
    "coupled_shell_pilot_verify.py": "4161b1c0426e57f1d416bbd88cb4b6149ae78312",
    "coupled_shell_bulk.py": "5bc4c9601ffce62d81fe968a711dab76093670a4",
    "shell_coarse_bulk_cursor.json": "8561e6e6ce341a0a82826a89f6c91c041d2edf23",
    "shell_refined_bulk_cursor.json": "ea4c7eb7dbceb944871b12cfcb169edaa93b4460",
}
MAX_PACKAGE_BYTES = 128 * 1024 * 1024
CHECKPOINT_FIBERS = 16
CONTROLLER_COMMIT = os.environ.get("GITHUB_SHA", "LOCAL")
PRIOR_CONTROLLER_SCRIPT_SHA256S = {
    "4c0cd3427795f14d985a05a8520c0657933c0af7": "092ea409e93face88479ebbadf965685f7236c4c228aa8db954b63a869f9bbcc",
    "e68ac5d7b900fbd3da6fbdf0b9d7445ecbe62290": "8698601747677d50cb609c3884948b82b1e8e6b3fc1d00d7c1a5e08fb08b2960",
}


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def validate_controller_identity(controller_commit, controller_sha256):
    prior_sha256 = PRIOR_CONTROLLER_SCRIPT_SHA256S.get(controller_commit)
    if prior_sha256 is not None:
        assert controller_sha256 == prior_sha256
    else:
        assert controller_commit == CONTROLLER_COMMIT
        assert controller_sha256 == sha256(__file__)


def blob_sha(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def canonical(value):
    return (json.dumps(value, sort_keys=True, separators=(",", ":")) + "\n").encode()


def pin(name):
    data = (ROOT / name).read_bytes()
    assert blob_sha(data) == PINS[name], name


def interval(value):
    assert len(value) == 2
    result = tuple(F(int(n), int(d)) for n, d in value)
    assert result[0] <= result[1] and all(int(d) > 0 for _, d in value)
    return result


def serial(value):
    return [[str(x.numerator), str(x.denominator)] for x in value]


def add(left, right):
    return tuple(x + y for x, y in zip(left, right))


def outward(value):
    precision = 10**40
    low, high = value
    return (
        F(low.numerator * precision // low.denominator, precision),
        F(-((-high.numerator * precision) // high.denominator), precision),
    )


def plan():
    shards = []
    for witness in ("coarse", "refined"):
        for index, width in enumerate(SHARD_WIDTH, 1):
            lo, hi = BOUNDS[index - 1], BOUNDS[index]
            assert hi - lo == width
            shards.append(
                {"id": f"{witness}-{index:02d}", "witness": witness, "lo": lo, "hi": hi, "fibers": width}
            )
    return shards


def verify_plan(shards=None):
    shards = plan() if shards is None else shards
    assert len(shards) == 16 and {x["id"] for x in shards} == {
        f"{name}-{index:02d}" for name in ("coarse", "refined") for index in range(1, 9)
    }
    for witness in ("coarse", "refined"):
        selected = sorted((x for x in shards if x["witness"] == witness), key=lambda x: x["lo"])
        assert selected[0]["lo"] == 34 and selected[-1]["hi"] == 4096
        assert all(a["hi"] == b["lo"] for a, b in zip(selected, selected[1:]))
        assert sum(x["fibers"] for x in selected) == 4062
    return shards


def preflight():
    for name in PINS:
        pin(name)
    import coupled_shell_bulk as bulk

    states = {}
    for witness in ("coarse", "refined"):
        state = bulk.state(witness)
        assert state["next_j"] == 34 and state["cumulative"] == 35 and state["remaining"] == 4062
        states[witness] = state
    shards = verify_plan()
    return {
        "status": "PASS_C27_06_PARALLEL_CONTROLLER_PREFLIGHT",
        "source_commit": SOURCE_COMMIT,
        "frozen_commit": FROZEN_COMMIT,
        "controller_commit": CONTROLLER_COMMIT,
        "controller_sha256": sha256(__file__),
        "checked_pins": PINS,
        "states": states,
        "shards": shards,
        "new_fibers": 8124,
        "final_fibers_per_witness": 4097,
        "shell_aliases": 29_116_416,
        "transfer_coordinate_intersections": 58_232_832,
        "core_aggregate_intersections": 56_868,
        "positive_outer_denominators": 8124,
        "checkpoint_fibers": CHECKPOINT_FIBERS,
        "max_package_bytes": MAX_PACKAGE_BYTES,
        "no_dispatch": True,
        "no_proposition_promotion": True,
    }


def asset_name(witness, lo, hi):
    return f"c27-06-{SOURCE_COMMIT[:12]}-{witness}-{lo:04d}-{hi:04d}.zip"


def validate_range(directory, witness, lo, hi):
    stem = f"shell_{witness}_{lo}_{hi}"
    paths = [directory / f"{stem}_receipt.json", directory / f"{stem}_rows.zip", directory / f"{stem}_verified.json"]
    assert all(x.is_file() for x in paths), paths
    receipt_raw = paths[0].read_bytes()
    receipt = json.loads(receipt_raw)
    verified_raw = paths[2].read_bytes()
    verified = json.loads(verified_raw)
    count = hi - lo
    assert receipt["name"] == verified["name"] == witness
    assert receipt["range"] == verified["range"] == [lo, hi]
    assert verified["status"] == "PASS_COUPLED_SHELL_BULK_RANGE"
    assert verified["receipt_sha256"] == sha256(paths[0])
    assert verified["archive_sha256"] == sha256(paths[1]) == receipt["archive_sha256"]
    assert verified["rows"] == verified["shell_offbase_checks"] == 3584 * count
    assert verified["shell_identity_intersections"] == 3584 * count
    assert verified["transfer_coordinate_intersections"] == 7168 * count
    assert verified["core_aggregate_intersections"] == 7 * count
    assert verified["positive_outer_denominators"] == count
    assert [x["j"] for x in verified["fibers"]] == list(range(lo, hi))
    shell = outer = (F(0), F(0))
    for fiber in verified["fibers"]:
        j = fiber["j"]
        assert fiber["signed_base"] == (-4096 if j == 4096 else j)
        assert interval(fiber["outer_delta"])[0] > 0
        assert F(*map(int, fiber["min_shell_D_lower"])) > 0
        weight = F((1 if j in (0, 4096) else 2) * 3325, 8192 * 11)
        shell = add(shell, tuple(weight * x for x in interval(fiber["shell_correction"])))
        outer = add(outer, tuple(weight * x for x in interval(fiber["outer_margin"])))
    assert shell == interval(verified["weighted_shell_correction"])
    return outward(shell), outward(outer), {x.name: sha256(x) for x in paths}


def deterministic_zip(directory, destination, files, manifest):
    assert not destination.exists(), destination
    with zipfile.ZipFile(destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in sorted(directory / x for x in files):
            info = zipfile.ZipInfo(path.name, (1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
        info = zipfile.ZipInfo("checkpoint_manifest.json", (1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o100644 << 16
        archive.writestr(info, canonical(manifest), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    assert destination.stat().st_size <= MAX_PACKAGE_BYTES


def verifier():
    import coupled_shell_bulk as bulk
    import coupled_shell_rows as rows

    pin("coupled_shell_pilot_verify.py")
    source = (ROOT / "coupled_shell_pilot_verify.py").read_text()
    guard = "and (a,b) in ((0,2),(4096,4097))"
    status = "PASS_COUPLED_SHELL_PILOT_RANGE"
    assert source.count(guard) == 1 and source.count(status) == 1
    source = source.replace(guard, "and 2<=a<b<=4096 and b-a<=4").replace(
        status, "PASS_COUPLED_SHELL_BULK_RANGE"
    )
    namespace = {"__file__": str(ROOT / "coupled_shell_pilot_verify.py"), "__name__": "parallel_verify"}
    exec(compile(source, "coupled_shell_parallel_verify", "exec"), namespace)
    return bulk, rows, namespace


def existing_packages(output_dir, witness, lo, hi):
    completed = []
    next_j = lo
    for package in sorted(output_dir.glob("c27-06-*.zip")):
        result = validate_package(package)
        manifest = result["manifest"]
        if manifest["witness"] != witness:
            continue
        if manifest["range"][1] <= lo or manifest["range"][0] >= hi:
            continue
        assert manifest["range"][0] == next_j
        next_j = manifest["range"][1]
        completed.append(result)
    return next_j, completed


def publish_package(package, release_tag, repository):
    if not release_tag or not repository:
        return
    result = subprocess.run(
        [
            "gh",
            "release",
            "view",
            release_tag,
            "--repo",
            repository,
            "--json",
            "assets",
        ],
        check=True,
        capture_output=True,
        text=True,
    )
    assets = {x["name"] for x in json.loads(result.stdout)["assets"]}
    if package.name not in assets:
        subprocess.run(
            ["gh", "release", "upload", release_tag, str(package), "--repo", repository],
            check=True,
        )
    readback = package.parent / ".release-readback"
    readback.mkdir(exist_ok=True)
    downloaded = readback / package.name
    assert not downloaded.exists()
    subprocess.run(
        [
            "gh",
            "release",
            "download",
            release_tag,
            "--repo",
            repository,
            "--dir",
            str(readback),
            "--pattern",
            package.name,
        ],
        check=True,
    )
    assert sha256(downloaded) == sha256(package)
    validate_package(downloaded)
    downloaded.unlink()
    print("PASS_PACKAGE_READBACK", release_tag, package.name, sha256(package), flush=True)


def run_shard(witness, lo, hi, output_dir, release_tag=None, repository=None):
    authorized = {"witness": witness, "lo": lo, "hi": hi}
    full_ranges = (
        {k: x[k] for k in ("witness", "lo", "hi")} for x in verify_plan()
    )
    assert authorized in full_ranges or (lo, hi) == (34, 50)
    output_dir.mkdir(parents=True, exist_ok=True)
    next_j, completed = existing_packages(output_dir, witness, lo, hi)
    assert lo <= next_j < hi or next_j == hi
    if next_j == hi:
        return completed
    bulk, rows, verify = verifier()
    namespace, pin_blob, derived = rows.receiver(witness)
    rows.receiver = lambda w: (
        (namespace, pin_blob, derived)
        if w == witness
        else (_ for _ in ()).throw(ValueError(w))
    )
    verify["core_source"] = bulk.core_loader(witness)
    for checkpoint_lo in range(next_j, hi, CHECKPOINT_FIBERS):
        checkpoint_hi = min(checkpoint_lo + CHECKPOINT_FIBERS, hi)
        work_dir = output_dir / f"work-{witness}-{checkpoint_lo:04d}-{checkpoint_hi:04d}"
        work_dir.mkdir()
        shell = outer = (F(0), F(0))
        files = []
        start = time.monotonic()
        for a in range(checkpoint_lo, checkpoint_hi, 4):
            b = min(a + 4, checkpoint_hi)
            names = [
                f"shell_{witness}_{a}_{b}_receipt.json",
                f"shell_{witness}_{a}_{b}_rows.zip",
                f"shell_{witness}_{a}_{b}_verified.json",
            ]
            assert not any((ROOT / x).exists() for x in names)
            sys.argv = ["coupled_shell_rows.py", witness, str(a), str(b)]
            rows.main()
            sys.argv = ["coupled_shell_pilot_verify.py", witness, str(a), str(b)]
            buffer = io.StringIO()
            with contextlib.redirect_stdout(buffer):
                verify["main"]()
            (ROOT / names[2]).write_text(buffer.getvalue())
            block_shell, block_outer, _ = validate_range(ROOT, witness, a, b)
            shell, outer = add(shell, block_shell), add(outer, block_outer)
            for name in names:
                shutil.move(ROOT / name, work_dir / name)
                files.append(name)
            print("PASS_SHELL_SUBRANGE", witness, a, b, flush=True)
        manifest = {
            "status": "PASS_C27_06_PARALLEL_CHECKPOINT",
            "source_commit": SOURCE_COMMIT,
            "frozen_commit": FROZEN_COMMIT,
            "controller_commit": CONTROLLER_COMMIT,
            "controller_sha256": sha256(__file__),
            "pins": PINS,
            "witness": witness,
            "range": [checkpoint_lo, checkpoint_hi],
            "fibers": checkpoint_hi - checkpoint_lo,
            "rows": (checkpoint_hi - checkpoint_lo) * 3584,
            "shell_offbase_checks": (checkpoint_hi - checkpoint_lo) * 3584,
            "shell_identity_intersections": (checkpoint_hi - checkpoint_lo) * 3584,
            "transfer_coordinate_intersections": (checkpoint_hi - checkpoint_lo) * 7168,
            "core_aggregate_intersections": (checkpoint_hi - checkpoint_lo) * 7,
            "positive_outer_denominators": checkpoint_hi - checkpoint_lo,
            "weighted_shell_correction": serial(shell),
            "weighted_outer_margin": serial(outer),
            "files": {x: {"sha256": sha256(work_dir / x), "bytes": (work_dir / x).stat().st_size} for x in files},
            "elapsed_seconds": time.monotonic() - start,
            "no_proposition_promotion": True,
        }
        package = output_dir / asset_name(witness, checkpoint_lo, checkpoint_hi)
        deterministic_zip(work_dir, package, files, manifest)
        shutil.rmtree(work_dir)
        completed.append(validate_package(package))
        print("PASS_PACKAGE", package, sha256(package), package.stat().st_size, flush=True)
        publish_package(package, release_tag, repository)
    return completed


def validate_package(package):
    assert Path(package).is_file() and Path(package).stat().st_size <= MAX_PACKAGE_BYTES
    temporary = ROOT / ".parallel-validate"
    assert not temporary.exists()
    temporary.mkdir()
    try:
        with zipfile.ZipFile(package) as archive:
            names = archive.namelist()
            assert len(names) == len(set(names)) and "checkpoint_manifest.json" in names
            assert all(Path(x).name == x and not Path(x).is_absolute() for x in names)
            archive.extractall(temporary)
        manifest = json.loads((temporary / "checkpoint_manifest.json").read_bytes())
        assert manifest["status"] == "PASS_C27_06_PARALLEL_CHECKPOINT"
        assert manifest["source_commit"] == SOURCE_COMMIT and manifest["frozen_commit"] == FROZEN_COMMIT
        validate_controller_identity(
            manifest["controller_commit"], manifest["controller_sha256"]
        )
        assert manifest["pins"] == PINS and manifest["no_proposition_promotion"] is True
        witness = manifest["witness"]
        lo, hi = manifest["range"]
        assert witness in ("coarse", "refined") and 34 <= lo < hi <= 4096 and hi - lo <= CHECKPOINT_FIBERS
        assert Path(package).name == asset_name(witness, lo, hi)
        expected = {
            f"shell_{witness}_{a}_{b}{suffix}"
            for a in range(lo, hi, 4)
            for b in (min(a + 4, hi),)
            for suffix in ("_receipt.json", "_rows.zip", "_verified.json")
        }
        assert set(manifest["files"]) == expected == set(names) - {"checkpoint_manifest.json"}
        shell = outer = (F(0), F(0))
        for a in range(lo, hi, 4):
            x, y, files = validate_range(temporary, witness, a, min(a + 4, hi))
            shell, outer = add(shell, x), add(outer, y)
            for name, digest in files.items():
                assert manifest["files"][name] == {
                    "sha256": digest,
                    "bytes": (temporary / name).stat().st_size,
                }
        assert interval(manifest["weighted_shell_correction"]) == shell
        assert interval(manifest["weighted_outer_margin"]) == outer
        count = hi - lo
        for key, expected_count in {
            "fibers": count,
            "rows": count * 3584,
            "shell_offbase_checks": count * 3584,
            "shell_identity_intersections": count * 3584,
            "transfer_coordinate_intersections": count * 7168,
            "core_aggregate_intersections": count * 7,
            "positive_outer_denominators": count,
        }.items():
            assert manifest[key] == expected_count
        return {"package_sha256": sha256(package), "package_bytes": Path(package).stat().st_size, "manifest": manifest}
    finally:
        shutil.rmtree(temporary)


def fanin(directory, require_complete=True):
    admitted = preflight()
    records = {"coarse": [], "refined": []}
    for package in sorted(Path(directory).glob("c27-06-*.zip")):
        record = validate_package(package)
        records[record["manifest"]["witness"]].append(record)
    for witness in ("coarse", "refined"):
        records[witness].sort(key=lambda x: x["manifest"]["range"])
        next_j = 34
        shell = interval(admitted["states"][witness]["weighted_shell_correction"])
        outer = interval(admitted["states"][witness]["weighted_outer_margin"])
        for record in records[witness]:
            manifest = record["manifest"]
            assert manifest["range"][0] == next_j
            next_j = manifest["range"][1]
            shell = add(shell, interval(manifest["weighted_shell_correction"]))
            outer = add(outer, interval(manifest["weighted_outer_margin"]))
        expected_end = 4096 if require_complete else 50
        assert next_j == expected_end and len(records[witness]) > 0
        admitted["states"][witness] = {
            "weighted_shell_correction": serial(shell),
            "weighted_outer_margin": serial(outer),
            "next_j": expected_end,
            "cumulative": expected_end + 1,
            "remaining": 4096 - expected_end,
        }
    flat = [x for values in records.values() for x in values]
    expected_fibers = 8124 if require_complete else 32
    assert sum(x["manifest"]["fibers"] for x in flat) == expected_fibers
    assert sum(x["manifest"]["rows"] for x in flat) == expected_fibers * 3584
    assert sum(x["manifest"]["shell_offbase_checks"] for x in flat) == expected_fibers * 3584
    assert sum(x["manifest"]["transfer_coordinate_intersections"] for x in flat) == expected_fibers * 7168
    assert sum(x["manifest"]["core_aggregate_intersections"] for x in flat) == expected_fibers * 7
    assert sum(x["manifest"]["positive_outer_denominators"] for x in flat) == expected_fibers
    return {
        "status": (
            "PASS_C27_06_COMPLETE_SAMPLED_FINITE_SHELL"
            if require_complete
            else "PASS_C27_06_PARALLEL_PILOT_PARTIAL_FANIN"
        ),
        "source_commit": SOURCE_COMMIT,
        "frozen_commit": FROZEN_COMMIT,
        "controller_commit": CONTROLLER_COMMIT,
        "controller_sha256": sha256(__file__),
        "coverage_per_witness": 4097 if require_complete else 51,
        "combined_coverage": 8194 if require_complete else 102,
        "witnesses": admitted["states"],
        "packages": flat,
        "holds": [
            "INFINITE_ALIAS_TAIL",
            "GLOBAL_POLE_IMAGE_ADDBACK",
            "OMITTED_GAMMA_TAIL",
            "CONTINUUM_SIGN",
            "FIXED_WITNESS_POSITIVITY",
            "WHOLE_BANK_PSD",
            "PROPOSITION_PROMOTION",
        ],
        "no_proposition_promotion": True,
    }


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("plan")
    commands.add_parser("preflight")
    shard = commands.add_parser("run-shard")
    shard.add_argument("witness", choices=("coarse", "refined"))
    shard.add_argument("lo", type=int)
    shard.add_argument("hi", type=int)
    shard.add_argument("output_dir", type=Path)
    shard.add_argument("--release-tag")
    shard.add_argument("--repo")
    package = commands.add_parser("verify-package")
    package.add_argument("package", type=Path)
    aggregate = commands.add_parser("fanin")
    aggregate.add_argument("directory", type=Path)
    aggregate.add_argument("--partial", action="store_true")
    args = parser.parse_args()
    if args.command == "plan":
        result = verify_plan()
    elif args.command == "preflight":
        result = preflight()
    elif args.command == "run-shard":
        result = [
            x["package_sha256"]
            for x in run_shard(
                args.witness, args.lo, args.hi, args.output_dir, args.release_tag, args.repo
            )
        ]
    elif args.command == "verify-package":
        result = validate_package(args.package)
    else:
        result = fanin(args.directory, require_complete=not args.partial)
    print(json.dumps(result, sort_keys=True, separators=(",", ":")))


if __name__ == "__main__":
    main()
