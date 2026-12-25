"""IV106 Q01 PFA 04: reconcile regenerated binder-repair sources with the failed native run.

Usage: python3 -I pfa04_delta.py <failed_run_zip> <generated_dir> <out.json>
<generated_dir> holds the 144 modules written by the repaired generator plus the repaired core.
Reads only; launches no Lean.
"""
import hashlib, json, pathlib, re, sys, zipfile
P = pathlib.Path
pre = 'ActualZetaIV106W02EnergyQ01'
zpath, gdir, out = P(sys.argv[1]), P(sys.argv[2]), P(sys.argv[3])
blob = lambda b: hashlib.sha1(b'blob ' + str(len(b)).encode() + b'\0' + b).hexdigest()
def agg(d):
    return hashlib.sha256(b''.join(n.encode() + b'\0' + d[n] for n in sorted(d))).hexdigest()
z = zipfile.ZipFile(zpath)
assert z.testzip() is None and len(z.namelist()) == len(set(z.namelist()))
old = {n.split('/')[-1][len(pre):-5]: z.read(n) for n in z.namelist()
       if n.startswith('staging/sources/') and n.endswith('.lean')}
new = {p.stem[len(pre):]: p.read_bytes() for p in gdir.glob('*.lean')}
assert len(old) == len(new) == 144 and set(old) == set(new)
assert agg(old) == 'd65d37825f5da3b7c70c668509901db27b7863416bf39a0846b48c210829abef'
assert blob(new['ProductionCore']) == '1bd816c36ba38f3818a2b13d62b1557814314fee'
expected = {
    ('ProductionCore', '∀ k<2^L, f k', '∀ k : ℕ, k < 2^L → f k'),
    ('ProductionCore', '∀ j<m, z j', '∀ j : ℕ, j < m → z j'),
    ('ProdParentAssembly', 'parentAll : ∀ i<8192, ', 'parentAll : ∀ i : ℕ, i < 8192 → '),
    ('ProdParentAssembly', '∧ ∀ i<8192, f i', '∧ ∀ i : ℕ, i < 8192 → f i'),
    ('ProdTableAssembly', 'tablePrefix : ∀ j<16384, ', 'tablePrefix : ∀ j : ℕ, j < 16384 → '),
}
seen = set(); changed = []
for n in sorted(old):
    a, b = old[n].decode().split('\n'), new[n].decode().split('\n')
    assert len(a) == len(b), n
    for i, (x, y) in enumerate(zip(a, b)):
        if x == y: continue
        hit = [e for e in expected if e[0] == n and e[1] in x and x.replace(e[1], e[2]) == y]
        assert len(hit) == 1, (n, i + 1, x, y)
        seen.add(hit[0]); changed.append({'module': n, 'line': i + 1})
assert seen == expected and len(changed) == 5
pat = re.compile(r'(∀|∃!?)\s*[^\s,:()]+\s*(<|≤|>|≥|≠|∈|∉|⊆|⊂)')
compact = [(n, i + 1) for n in new for i, l in enumerate(new[n].decode().split('\n')) if pat.search(l)]
assert not compact, compact
bad = [n for n in new if re.search(rb'\b(sorry|admit|axiom|native_decide|unsafe)\b', new[n])]
assert not bad
rec = {'old_source_aggregate': agg(old), 'new_source_aggregate': agg(new), 'modules': 144,
       'changed_lines': changed, 'compact_bounded_binders_remaining': 0,
       'forbidden_tokens': 0, 'core_blob': blob(new['ProductionCore'])}
out.write_text(json.dumps(rec, indent=2) + '\n')
print(json.dumps(rec, indent=2))
