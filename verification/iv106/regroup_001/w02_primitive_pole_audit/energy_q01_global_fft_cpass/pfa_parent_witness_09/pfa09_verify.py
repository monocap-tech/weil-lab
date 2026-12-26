"""IV106 Q01 PFA 09: static checks for the seven parent-witness transforms.
Usage: python3 -I pfa09_verify.py <lane_copy> <witness_zip> <scratch> <out.json>. No Lean."""
import ast, hashlib, json, pathlib, re, subprocess, sys, zipfile
P = pathlib.Path
lane, wz, scratch, out = map(P, sys.argv[1:5]); assert not scratch.exists()
pre = 'ActualZetaIV106W02EnergyQ01'; Pp = 10**40; Dd = 2**87
W = {'cB': ('coarse', 'B'), 'cC': ('coarse', 'C'), 'cD': ('coarse', 'D'), 'rA': ('refined', 'A'), 'rB': ('refined', 'B'), 'rC': ('refined', 'C'), 'rD': ('refined', 'D')}
exp_all = json.loads((lane / 'FFT_PARENT_WITNESS_EXPECTED_NAMES.json').read_text()); assert set(exp_all) == set(W)
pilot = json.loads((lane / 'FFT_PARENT_PILOT_EXPECTED_NAMES.json').read_text())
src_txt = zipfile.ZipFile(wz).read('qwitness/' + pre + 'WitnessMass.lean').decode()
def witness(w, k):  # independent parse: concatenate the named blocks in the order the definition lists them
    names = re.search(r'^def neutralIV106W02QAC_' + w + '_' + k + r'data : .*? := (.*)$', src_txt, re.M).group(1).split(' ++ ')
    out = []
    for nm in names:
        out += ast.literal_eval(re.search(r'^private def ' + re.escape(nm) + r' : .*? := (\[.*\])$', src_txt, re.M).group(1))
    return out
rec = {}
for t, (w, k) in W.items():
    src = scratch / t
    subprocess.run([sys.executable, str(lane / 'generate_fft_parent_witness.py'), str(wz), t, str(src), str(scratch / f'{t}.json')], check=True, capture_output=True)
    for n in ('ProductionCore', 'PilotCore'):
        (src / (pre + n + '.lean')).write_bytes((lane / (pre + n + '.lean')).read_bytes())
    files = {p.stem[len(pre):]: p.read_text() for p in src.glob('*.lean')}
    exp = exp_all[t]; assert set(exp) <= set(files) and len(exp) == 252
    for n, names in exp.items():
        assert re.findall(r'^theorem (\w+)\b', files[n], re.M) == names, n
        assert not re.search(r'\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|ofReduceBool)\b', files[n]), n
    for n in ('ProductionCore', 'PilotCore', 'ScalePrefix4096'): assert exp[n] == pilot[n]
    imp = {n: re.findall(r'^import WeilDefect\.Arithmetic\.' + pre + r'(\w+)\s*$', files[n], re.M) for n in exp}
    assert sorted({d for v in imp.values() for d in v if d not in exp}) == ['FixedWitnessAdapter', 'ScaleCore']
    assert f'neutralIV106W02QFX_parent neutralIV106W02QAC_{w}_{k}data' in files[f'W{t}Input']
    def blocks(n):
        ls = re.findall(r' : List QGSPoint := \[\n(.*?)\n\]', files[n], re.S)
        return [(int(x), int(y)) for l in ls for x, y in re.findall(r'\((-?\d+),(-?\d+)\)', l)]
    a = witness(w, k); assert len(a) == 665
    q = lambda m: ((Pp * m) // Dd, int((Pp * m) % Dd != 0))
    for kk in range(6):
        c = min(128, 665 - 128 * kk); assert blocks(f'ScaleDataW{t}AQ{kk:02d}00')[:c] == [q(m) for m in a[128*kk:128*kk+c]]
    rev = lambda i: int(format(i, '013b')[::-1], 2)
    A = [(q(a[rev(i)])[0], 0) if rev(i) < 665 else (0, 0) for i in range(8192)]
    assert sum((blocks(f'ScaleDataW{t}AP{kk:02d}00') for kk in range(8)), []) == A
    Z = sum((blocks(f'ScaleDataZ{g:02d}') for g in range(4)), []); assert len(Z) == 4096 and Z[0] == (Pp, 0)
    cmf = lambda x, y: ((x[0]*y[0]-x[1]*y[1])//Pp, (x[0]*y[1]+x[1]*y[0])//Pp)
    E = 1; Es = [1]
    for s in range(13):
        h = 2**s; stride = 2**(12-s); nxt = []
        for i in range(8192):
            b, kk = divmod(i, 2*h); sgn = 1 if kk < h else -1; kk = kk if kk < h else kk - h
            x, y = A[2*b*h+kk], cmf(A[(2*b+1)*h+kk], Z[kk*stride]); nxt.append((x[0]+sgn*y[0], x[1]+sgn*y[1]))
        B = max(abs(p[0])+abs(p[1]) for p in A); R = 2*E - ((-(151514*(B+E))) // Pp) + 2
        assert sum((blocks(f'ScaleDataW{t}S{s+1:02d}{g:02d}') for g in range(8)), []) == nxt, (t, s)
        assert f' {B} {R} (by decide)' in files[f'W{t}S{s:02d}Assembly'], (t, s)
        A, E = nxt, R; Es.append(R)
    ch = files[f'W{t}Chain']
    for s in range(1, 14): assert f' {s}=some (f,{Es[s]}) ∧' in ch, (t, s)
    rec[t] = {'witness': f'{w}_{k}', 'modules': 252, 'audit_modules': sum(bool(v) for v in exp.values()), 'names': sum(map(len, exp.values())),
              'terminal_E': Es[-1], 'source_aggregate': hashlib.sha256(b''.join(n.encode()+b'\0'+files[n].encode() for n in sorted(exp))).hexdigest()}
names_all = [x for t in exp_all for v in exp_all[t].values() for x in v if 'QPW_' in x]; assert len(names_all) == len(set(names_all))
out.write_text(json.dumps(rec, indent=1) + '\n'); print(json.dumps(rec, indent=1))
