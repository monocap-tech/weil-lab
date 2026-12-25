"""PFA 05: exercise the repaired archive_guard on the actual run 51825346814 staging evidence.
Usage: python3 -I guard_test.py <runner.py> <run_zip> <scratch_dir> <out.json>"""
import ast, json, pathlib, sys, zipfile, types, re, os, zlib
P = pathlib.Path
runner, zp, scratch, out = P(sys.argv[1]), P(sys.argv[2]), P(sys.argv[3]), P(sys.argv[4])
tree = ast.parse(runner.read_text())
keep = [n for n in tree.body if isinstance(n, (ast.FunctionDef, ast.ClassDef)) and n.name in ('Stop', 'packed', 'archive_guard')]
keep += [n for n in tree.body if isinstance(n, ast.Assign) and any(getattr(t, 'id', '') == 'packed_cache' for t in n.targets)]
ev = scratch / 'staging'; assert not scratch.exists()
z = zipfile.ZipFile(zp); assert z.testzip() is None
for i in z.infolist():
    if i.filename.startswith('staging/') and not i.is_dir():
        d = scratch / i.filename; d.parent.mkdir(parents=True, exist_ok=True); d.write_bytes(z.read(i))
ns = {'ev': ev, 'route': {}, 'zlib': zlib, 'P': P}
exec(compile(ast.Module(body=keep, type_ignores=[]), 'runner_subset', 'exec'), ns)
actual_zip = sum(i.compress_size + 30 + 46 + 2 * len(i.filename) for i in z.infolist() if i.filename.startswith('staging/'))
raw = sum(i.file_size for i in z.infolist() if i.filename.startswith('staging/'))
ns['archive_guard']()  # must pass: the evidence that tripped the old guard is ~20 MB compressed
est = ns['route']['evidence_bytes_packed_estimate']
assert ns['route']['evidence_bytes_uncompressed'] == raw
assert est >= actual_zip * 0.98, (est, actual_zip)
# Boundary: add incompressible bytes until the compressed estimate crosses 80 MiB exactly.
pad = ev / 'pad.bin'
room = 80 * 1024**2 - est
pad.write_bytes(os.urandom(max(0, room - 65536)))
ns['packed_cache'].clear(); ns['archive_guard'](); below = ns['route']['evidence_bytes_packed_estimate']
pad.write_bytes(os.urandom(room + 65536))
try:
    ns['archive_guard'](); tripped = False
except ns['Stop'] as e:
    tripped = e.kind == 'L_RESOURCE' and 'compressed' in e.detail
pad.unlink()
# Projection to the full 144-module inventory from the measured per-class object sizes.
m = json.loads(z.read('staging/measurements.json'))
rec = {'raw_staging_bytes': raw, 'packed_estimate': est, 'actual_zip_bytes_staging': actual_zip,
       'estimate_over_actual': round(est / actual_zip, 4), 'below_boundary_estimate': below,
       'over_boundary_tripped': tripped, 'built_targets': sum(k.endswith('_build') for k in m)}
assert below <= 80 * 1024**2 and tripped
out.write_text(json.dumps(rec, indent=2) + '\n'); print(json.dumps(rec, indent=2))
