"""IV106 Q01 PFA 06: reconcile contrastZero repair sources with staging run 51829329114.
Usage: python3 -I pfa06_delta.py <run_zip> <generated_dir> <out.json>. Reads only; no Lean."""
import hashlib, json, pathlib, re, sys, zipfile
P = pathlib.Path; pre = 'ActualZetaIV106W02EnergyQ01'
zpath, gdir, out = P(sys.argv[1]), P(sys.argv[2]), P(sys.argv[3])
agg = lambda d: hashlib.sha256(b''.join(n.encode() + b'\0' + d[n] for n in sorted(d))).hexdigest()
z = zipfile.ZipFile(zpath); assert z.testzip() is None
old = {n.split('/')[-1][len(pre):-5]: z.read(n) for n in z.namelist() if n.startswith('staging/sources/') and n.endswith('.lean')}
new = {p.stem[len(pre):]: p.read_bytes() for p in gdir.glob('*.lean')}
assert len(old) == len(new) == 144 and set(old) == set(new)
assert agg(old) == '1827e760eebeaeee211ff59abbd3f33e92829bf9e367bb11a296789071d254b1'  # PFA 04 regenerated set
diff = [n for n in old if old[n] != new[n]]
assert diff == ['ProdContrastAssembly'], diff
Q = 'neutralIV106W02QPS_'
o_old = f'  rw [{Q}E0C] at hf\n  refine ⟨f,hf,?_,?_⟩\n'
o_new = f'  refine ⟨f,hf.trans (by rw [{Q}E0C]),?_,?_⟩\n'
a, b = old[diff[0]].decode(), new[diff[0]].decode()
assert a.count(o_old) == 1 and a.replace(o_old, o_new) == b
stmt = lambda s: re.findall(r'^theorem .*?:= by$', s, re.M)
assert stmt(a) == stmt(b)  # statement line unchanged
assert not any(re.search(rb'\b(sorry|admit|axiom|native_decide|unsafe)\b', v) for v in new.values())
rec = {'old_source_aggregate': agg(old), 'new_source_aggregate': agg(new), 'changed_modules': diff,
       'statement_unchanged': True, 'modules': 144}
out.write_text(json.dumps(rec, indent=2) + '\n'); print(json.dumps(rec, indent=2))
