#!/usr/bin/env python3
"""NF729 capsule preflight; does not extract or admit compiled objects."""
import hashlib,json,stat,sys,zipfile
from pathlib import Path,PurePosixPath
p=Path(sys.argv[1])
with p.open("rb") as f:
    assert hashlib.file_digest(f,"sha256").hexdigest()=="e9f31c3780a7ea2c52a6b4f3df0e9c22f351b123fe9fde94be0161eec2c6a687"
with zipfile.ZipFile(p) as z:
    names=z.namelist()
    assert len(names)==len(set(names))==2718
    assert z.testzip() is None
    for item in z.infolist():
        q=PurePosixPath(item.filename)
        assert not q.is_absolute() and ".." not in q.parts
        assert not stat.S_ISLNK(item.external_attr>>16)
    objects={n for n in names if n.endswith(".olean")}
    assert len(objects)==544
    prefix=".lake/build/lib/lean/WeilDefect/"
    for family in ("NF702Inputs","NF703Cache"):
        expected={prefix+"Generated/"+family+"/"+n+".olean" for n in ["Data"]+[f"Rows{i:03d}" for i in range(0,242,4)]}
        assert {n for n in objects if n.startswith(prefix+"Generated/"+family+"/")}==expected
    assert prefix+"Arithmetic/ActualZetaOriginalPhysicalTriangularCacheAssembly.olean" in objects
    assert not any("/NF706/" in n for n in objects)
    audit=json.loads(z.read("nf729-000-original-audit.json"))
    assert audit["kind"]=="Original" and audit["quad_first_coordinate"]==0 and audit["quad_end_coordinate"]==32
    expected={"nf729OriginalHDQuad000","nf729OriginalAQuad000"}
    assert set(audit["theorems"])==set(audit["axioms"])==expected
    assert all(set(v)=={"propext","Classical.choice","Quot.sound"} for v in audit["axioms"].values())
    hashes={}
    for n in sorted(objects):
        with z.open(n) as f: hashes[n]=hashlib.file_digest(f,"sha256").hexdigest()
    print(json.dumps({"schema":"F42-P07c-NF729-capsule-preflight-v1","archive_sha256":"e9f31c3780a7ea2c52a6b4f3df0e9c22f351b123fe9fde94be0161eec2c6a687","members":len(names),"object_hashes":hashes,"input_objects":62,"cache_objects":62,"historical_audit":audit,"admission":False,"import_authorized":False},sort_keys=True))
