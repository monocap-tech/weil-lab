#!/usr/bin/env python3
"""Restore only original source dependencies for the bounded F42 pilot."""
import hashlib, json, sys, zipfile
from pathlib import Path

archives, root = map(Path, sys.argv[1:])
pins = {
    14582437652: "258637da71e96468ed7c6ac5b0a4480ce06cdee9989aef8e71a4cd09059789e0",
    14644051272: "12bb99f055e9fe8843b33ca110877729114331b6e68361b98f8b449357ae3a55",
    14584532470: "dd086c1070dfd819eefd0598fd6d0cb5a2b4cd1dfde3e34d00f18c5be9c0d6b5",
}
def digest(data): return hashlib.sha256(data).hexdigest()
def openzip(i):
    p = archives / f"github-actions-artifact-{i}.zip"
    with p.open("rb") as f:
        assert hashlib.file_digest(f, "sha256").hexdigest() == pins[i]
    z = zipfile.ZipFile(p)
    assert len(z.namelist()) == len(set(z.namelist()))
    assert z.testzip() is None
    return z
def put(rel, data):
    p = root / rel
    assert p.resolve().is_relative_to(root.resolve())
    if p.exists():
        assert p.read_bytes() == data, f"conflicting existing source: {rel}"
    else:
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
    return digest(data)
with openzip(14582437652) as i, openzip(14644051272) as c, openzip(14584532470) as p:
    files = {}
    inputs = sorted(n for n in i.namelist() if n.startswith("WeilDefect/Generated/NF702Inputs/") and n.endswith(".lean"))
    assert len(inputs) == 70
    for n in inputs:
        data = i.read(n)
        assert data == c.read(n)
        files[n] = put(n, data)
    cache = sorted(n for n in c.namelist() if n.startswith("WeilDefect/Generated/NF703Cache/") and n.endswith(".lean"))
    assert cache and "WeilDefect/Generated/NF703Cache/Data.lean" in cache
    for n in cache:
        files[n] = put(n, c.read(n))
    m = json.loads(p.read("manifest.json"))
    assert digest(p.read("manifest.json")) == "abcab338b5d460ffb44a505c49c3fd36ccaa657636f622ab660922a4863d99b8"
    for name in ("Common.lean", "Block000.lean"):
        data = p.read(name)
        assert digest(data) == next(f["sha256"] for f in m["files"] if f["file"] == name)
        n = "WeilDefect/Generated/NF706/" + name
        files[n] = put(n, data)
    print(json.dumps({"admission":False,"inputs":len(inputs),"cache":len(cache),"packed":2,"files":files},sort_keys=True))
