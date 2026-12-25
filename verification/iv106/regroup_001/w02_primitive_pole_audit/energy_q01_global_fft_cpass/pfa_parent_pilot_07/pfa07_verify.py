"""IV106 Q01 PFA 07 (parent-transform pilot): static checks on the generated pilot sources.
Usage: python3 -I pfa07_verify.py <lane_dir_copy> <witness_zip> <scratch> <out.json>. No Lean."""
import ast, hashlib, json, pathlib, re, subprocess, sys
P = pathlib.Path
lane, wz, scratch, out = map(P, sys.argv[1:5])
pre = 'ActualZetaIV106W02EnergyQ01'
assert not scratch.exists(); src = scratch / 'src'
subprocess.run([sys.executable, str(lane / 'generate_fft_production_staging.py'), str(wz), str(src), str(scratch / 'f.json')], check=True)
subprocess.run([sys.executable, str(lane / 'generate_fft_parent_pilot.py'), str(wz), str(src), str(scratch / 'p.json')], check=True)
for n in ('ProductionCore', 'PilotCore'):
    (src / (pre + n + '.lean')).write_bytes((lane / (pre + n + '.lean')).read_bytes())
files = {p.stem[len(pre):]: p.read_text() for p in src.glob('*.lean')}
exp = json.loads((lane / 'FFT_PARENT_PILOT_EXPECTED_NAMES.json').read_text())
assert set(exp) <= set(files) and len(exp) == 251
for n, names in exp.items():
    assert re.findall(r'^theorem (\w+)\b', files[n], re.M) == names, n
    assert not re.search(r'\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|ofReduceBool)\b', files[n]), n
imp = {n: re.findall(r'^import WeilDefect\.Arithmetic\.' + pre + r'(\w+)\s*$', files[n], re.M) for n in exp}
ext = sorted({d for v in imp.values() for d in v if d not in exp})
assert ext == ['FixedWitnessAdapter', 'ScaleCore'], ext
seen, stack = set(), set()
def visit(n):
    if n in seen: return
    assert n not in stack; stack.add(n)
    for d in imp[n]:
        if d in exp: visit(d)
    stack.discard(n); seen.add(n)
visit('PilotChain'); assert seen == set(exp)
stag = json.loads((lane / 'FFT_PRODUCTION_STAGING_EXPECTED_NAMES.json').read_text())
same = [n for n in exp if n in stag]
assert all(exp[n] == stag[n] for n in same) and len(same) == 45
# Independent stage recomputation from the literal sources, using the QGS_step form.
def block_vals(n):
    ls = re.findall(r' : List QGSPoint := \[\n(.*?)\n\]', files[n], re.S)
    return [(int(x), int(y)) for l in ls for x, y in re.findall(r'\((-?\d+),(-?\d+)\)', l)]
def state(label): return sum((block_vals(f'ScaleData{label}{g:02d}') for g in range(len([k for k in files if re.fullmatch(f'ScaleData{label}\\d\\d', k)]))), [])
Pp = 10**40
cmf = lambda a, b: ((a[0]*b[0]-a[1]*b[1])//Pp, (a[0]*b[1]+a[1]*b[0])//Pp)
Z = state('Z'); assert len(Z) == 4096 and Z[0] == (Pp, 0)
parent = sum((block_vals(f'ScaleDataProdAP{k:02d}00') for k in range(8)), [])
assert len(parent) == 8192
A = parent; L = 13; E = 1; Es = [1]
pj = json.loads((scratch / 'p.json').read_text())
for s in range(L):
    h = 2**s; stride = 2**(L-(s+1)); nxt = []
    for i in range(8192):
        b, k = divmod(i, 2*h)
        if k < h: x, y = A[2*b*h+k], cmf(A[(2*b+1)*h+k], Z[k*stride]); nxt.append((x[0]+y[0], x[1]+y[1]))
        else:
            k -= h; x, y = A[2*b*h+k], cmf(A[(2*b+1)*h+k], Z[k*stride]); nxt.append((x[0]-y[0], x[1]-y[1]))
    B = max(abs(p[0])+abs(p[1]) for p in A)
    R = 2*E + -((-(151514*(B+E))) // Pp) + 2
    lit = state(f'PA{s+1:02d}'); assert lit == nxt, s
    asm = files[f'PilotS{s:02d}Assembly']
    assert f' {B} {R} (by decide)' in asm and pj['stages'][s]['B'] == B and pj['stages'][s]['R'] == R
    A, E = nxt, R; Es.append(R)
assert Es == pj['E']
chain = files['PilotChain']
for s in range(1, L+1): assert f' {s}=some (f,{Es[s]}) ∧' in chain
rec = {'modules': len(exp), 'audit_modules': sum(bool(v) for v in exp.values()), 'names': sum(map(len, exp.values())),
       'staging_reused_modules': 45, 'external_roots': ext, 'stages_recomputed': L, 'E': Es,
       'final_B': pj['stages'][-1]['B'], 'source_bytes': sum(len(files[n].encode()) for n in exp),
       'source_aggregate': hashlib.sha256(b''.join(n.encode()+b'\0'+files[n].encode() for n in sorted(exp))).hexdigest()}
out.write_text(json.dumps(rec, indent=2)+'\n'); print(json.dumps(rec, indent=2))
