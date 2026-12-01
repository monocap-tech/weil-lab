#!/usr/bin/env python3
"""Reconstruct frozen F08 sources from PAL-01 module ports in a CI checkout.

The original F08 producer jobs run in the immutable Lean 4.34 IV023 project.
Only the mechanical module wrapper is removed here. Every reconstructed file
must match its original, pinned Git blob before the producer's own pin checks
and Lean build run. This edits only the disposable Actions checkout.
"""
import hashlib
import json
import pathlib
import re
import sys


def git_blob_sha(data: bytes) -> str:
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\\0" + data).hexdigest()


def legacy_source(source: bytes) -> bytes:
    if not source.startswith(b"module\\n"):
        raise ValueError("missing PAL-01 module header")
    body = source[len(b"module\\n"):]
    body, imports = re.subn(rb"(?m)^public import ", b"import ", body)
    if not imports:
        raise ValueError("missing public imports")
    markers = (b"\\npublic section\\n", b"\\n@[expose] public section\\n")
    occurrences = sum(body.count(marker) for marker in markers)
    if occurrences != 1:
        raise ValueError(f"expected one public section, found {occurrences}")
    marker = next(marker for marker in markers if marker in body)
    return body.replace(marker, b"", 1)


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: reconstruct-f08-legacy.py CANDIDATE_ROOT")
    root = pathlib.Path(sys.argv[1])
    manifest = json.loads((root / "verification/f08/pal01-legacy-source-pins.json").read_text())
    if manifest["baseline_commit"] != "3f37f9934f85e70757c0250f4d00df5ddada41f0":
        raise SystemExit("unexpected baseline commit")
    pins = manifest["legacy_blobs"]
    if len(pins) != 35:
        raise SystemExit(f"expected 35 pinned F08 sources, found {len(pins)}")
    restored = []
    for relative, expected in sorted(pins.items()):
        if not re.fullmatch(r"verification/f08/f08_[0-9]{3}/[A-Za-z0-9_]+\\.lean", relative):
            raise SystemExit(f"unexpected source path: {relative}")
        path = root / relative
        try:
            old = legacy_source(path.read_bytes())
        except (OSError, ValueError) as error:
            raise SystemExit(f"{relative}: {error}") from error
        actual = git_blob_sha(old)
        if actual != expected:
            raise SystemExit(f"{relative}: reconstructed blob {actual} != pinned {expected}")
        restored.append((path, old))
    # Validate the whole set before changing any checkout file.
    for path, data in restored:
        path.write_bytes(data)
    print(f"Reconstructed {len(restored)} exact original F08 sources from PAL-01 module ports")


if __name__ == "__main__":
    main()
