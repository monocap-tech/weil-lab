"""IV106 Q01 PFA 15: static checks for the contrast-transform continuation 3 (26 stage jobs with an ordered family, 2 chains; reuses 51 passed jobs).
Usage: python3 -I pfa15_verify.py <lane_copy> <witness_zip> <scratch> <out.json>. No Lean."""
import ast, hashlib, json, pathlib, re, subprocess, sys, zipfile
P = pathlib.Path
lane, wz, scratch, out = (P(x).resolve() for x in sys.argv[1:5]); assert not scratch.exists()
pre = 'ActualZetaIV106W02EnergyQ01'; Pp = 10**40; Dd = 2**87; N = 262144; L = 18; M = 21280; T = 4849626
ROOT = (9999999997127567068494139722186417760890, -239684498084182187291865771650218201)
exp = json.loads((lane / 'FFT_CONTRAST_FULL_EXPECTED_NAMES.json').read_text())
plan = json.loads((lane / 'FFT_CONTRAST_FULL_PLAN.json').read_text())
rec = {}
def blob(b): return hashlib.sha1(b'blob ' + str(len(b)).encode() + b'\0' + b).hexdigest()
sha = lambda b: hashlib.sha256(b).hexdigest()
# 1. Workflow pins and sparse paths.
wf = (lane / 'FFT_CONTRAST_FULL_CONTINUE3_WORKFLOW_DORMANT.yml').read_text()
pins = re.findall(r'test "\$\(git hash-object "\$d/([^"]+)"\)" = ([0-9a-f]{40})', wf)
assert len(pins) == 2 * 20, len(pins)
for f, h in pins: assert blob(((lane / f) if (lane / f).exists() else (lane.parent / f)).read_bytes()) == h, f
repo = lane.parents[4]
sparse = sorted(set(re.findall(r'^            (/verification/\S+)$', wf, re.M)))
for s in sparse:
    if '*' in s: assert list(repo.glob(s.lstrip('/'))), s
    else: assert (repo / s.lstrip('/')).is_file(), s
mx = re.findall(r'^        job: \[(.*)\]$', wf, re.M); FIXED = [f'{t}s{s:02d}' for t in 'cr' for s in range(5, 18)]
assert len(mx) == 2 and mx[0].split(', ') == FIXED and mx[1].split(', ') == ['cchain', 'rchain']
rec.update(pins=len(set(pins)), sparse_paths=len(sparse), jobs=len(plan))
# 2. Deterministic generation (two runs) and the plan written by the generator equals the frozen plan.
srcs = []
for k in ('a', 'b'):
    d = scratch / k; d.mkdir(parents=True)
    subprocess.run([sys.executable, str(lane / 'generate_fft_contrast_full.py'), str(wz), str(d), str(scratch / f'fx_{k}.json'), '--plan', str(scratch / f'plan_{k}.json')], check=True, capture_output=True)
    assert (scratch / f'plan_{k}.json').read_bytes() == (lane / 'FFT_CONTRAST_FULL_PLAN.json').read_bytes()
    srcs.append({p.stem[len(pre):]: sha(p.read_bytes()) for p in d.glob('*.lean')})
assert srcs[0] == srcs[1]
d = scratch / 'a'
subprocess.run([sys.executable, str(lane / 'generate_fft_production_staging.py'), str(wz), str(scratch / 'st'), str(scratch / 'st.json')], check=True, capture_output=True)
def text(n):
    for p in (d / (pre + n + '.lean'), scratch / 'st' / (pre + n + '.lean'), lane / (pre + n + '.lean')):
        if p.exists(): return p.read_text()
    raise KeyError(n)
rec['deterministic_sources'] = len(srcs[0])
# 3. Manifest, tokens, imports, job closure.
assert len(exp) == 9046 and sum(map(len, exp.values())) == 6106
names = [x for v in exp.values() for x in v]; assert len(names) == len(set(names))
files = {}
for n, ns in exp.items():
    t = text(n); files[n] = t
    assert re.findall(r'^theorem (\w+)\b', t, re.M) == ns, n
    assert not re.search(r'\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|ofReduceBool)\b', t), n
imp = {n: re.findall(r'^import WeilDefect\.Arithmetic\.' + pre + r'(\w+)\s*$', t, re.M) for n, t in files.items()}
assert sorted({x for v in imp.values() for x in v if x not in exp}) == ['FixedWitnessAdapter', 'ScaleCore']
own = {m: j for j, v in plan.items() for m in v['modules']}
def closure(j):  # modules a job may import: own, local, and upstream jobs' own modules
    return set(plan[j]['modules']) | set(plan[j]['local']) | {m for u in plan[j]['upstream'] for m in plan[u]['modules']}
for j, v in plan.items():
    ok = closure(j)
    for m in v['modules'] + v['local']:
        for x in imp[m]:
            assert x in ok or x in ('FixedWitnessAdapter', 'ScaleCore'), (j, m, x)
            if x in own and own[x] != j: assert own[x] in v['upstream'], (j, m, x)
        if m in v['local']: assert m in ('ProductionCore', 'ProdRadii', 'PilotCore'), m
assert set(own) | {'ProductionCore', 'ProdRadii', 'PilotCore'} == set(exp)
for n, t in files.items():
    if re.fullmatch(r'ScaleData(CZ|CSa|CSb|CF[cr]\d\d)(\d\d|B\d{3}|G\d\d)?', n): assert not re.search(r'^def ', t, re.M), n
# 4. Coarse stage-zero sources equal the admitted probe sources (native digests of runs 51975342735 and 51995586943).
nat = {}
for z, j in (('run_51975342735_s0.zip', 's0'), ('run_51975342735_s1.zip', 's1'), ('run_51995586943_final.zip', 'final')):
    m = json.loads(zipfile.ZipFile(lane / 'evidence' / z).read('staging/measurements.json'))
    nat.update({k[:-6]: v['source_sha256'] for k, v in m.items() if k.endswith('_build')})
coarse_reuse = [n for n in exp if re.fullmatch(r'ScaleDataCS[ab](\d\d|G\d\d)?|ContrastSeamIn(\d\d|All)|ProductionCore|ProdRadii', n)]
for n in coarse_reuse: assert sha(text(n).encode()) == nat[n], n
rec['coarse_reused_modules_match_native'] = len(coarse_reuse)
# 5. Independent arithmetic: rows parsed from the archive, table, all 18 stages of both transforms.
src_txt = zipfile.ZipFile(wz).read('qwitness/' + pre + 'WitnessMass.lean').decode()
def rows(w):
    nm = re.search(r'^def neutralIV106W02QAC_' + w + r'_Qdata : .*? := (.*)$', src_txt, re.M).group(1).split(' ++ ')
    out = []
    for x in nm: out += ast.literal_eval(re.search(r'^private def ' + re.escape(x) + r' : .*? := (\[.*\])$', src_txt, re.M).group(1))
    assert len(out) == 665 and all(len(r) == 32 for r in out); return [m for r in out for m in r]
def state(lab, nb):
    vals = {}
    pat = r'^noncomputable def neutralIV106W02QSU_data' + lab + r'(\d{3})_(\d\d) : List QGSPoint := \[\n(.*?)\n\]'
    for n, t in files.items():
        if re.fullmatch(f'ScaleData{lab}(\\d\\d|B\\d{{3}})', n):
            for k, tt, body in re.findall(pat, t, re.M | re.S):
                vals[(int(k), int(tt))] = [(int(x), int(y)) for x, y in re.findall(r'\((-?\d+),(-?\d+)\)', body)]
    assert len(vals) == nb * 16
    o = []
    for k in range(nb):
        for t in range(16): v = vals[(k, t)]; assert len(v) == 64; o += v
    return o
cmul = lambda a, b: ((a[0] * b[0] - a[1] * b[1]) // Pp, (a[0] * b[1] + a[1] * b[0]) // Pp)
z = [(Pp, 0)]
for _ in range(N // 2 - 1): z.append(cmul(z[-1], ROOT))
assert state('CZ', 128) == z
rev = lambda i: int(format(i, '018b')[::-1], 2)
sz = lambda p: abs(p[0]) + abs(p[1])
lab = lambda t, s: {('c', 0): 'CSa', ('c', 1): 'CSb'}.get((t, s), f'CF{t}{s:02d}')
for t, w in (('c', 'coarse'), ('r', 'refined')):
    ms = rows(w); assert len(ms) == M
    A = [((Pp * ms[rev(i)]) // Dd, 0) if rev(i) < M else (0, 0) for i in range(N)]
    assert state(lab(t, 0), 256) == A
    E = 1; Es = [1]
    for s in range(L):
        h = 2 ** s; q = N // (2 * h); B = max(map(sz, A)); outp = [None] * N; mxs = []
        for b in range(q):
            for j in range(h):
                u = b * 2 * h + j; v = u + h; y = cmul(A[v], z[j * q])
                outp[u] = (A[u][0] + y[0], A[u][1] + y[1]); outp[v] = (A[u][0] - y[0], A[u][1] - y[1])
        for tt in range(N // 2):
            bb, jj = divmod(tt, h); u = bb * 2 * h + jj; mxs.append(max(sz(A[u]), sz(A[u + h])))
        R = 2 * E + (T * (B + E) + Pp - 1) // Pp + 2
        assert state(lab(t, s + 1), 256) == outp, (t, s)
        fixed = f'{t}s{s:02d}' in FIXED; fam = files.get(f'ContrastFull{t.upper()}S{s:02d}Family', ''); assert bool(fam) == fixed, (t, s)
        asm = files[f'ContrastFull{t.upper()}S{s:02d}Assembly'] + fam
        cm_ = [max(mxs[c * 1024:(c + 1) * 1024]) for c in range(128)]
        assert f'[{",".join(map(str, cm_))}].getD c' + ('' if fixed else '.val') + ' 0' in asm and f' {T} {E} {B} {R} (by decide) (by norm_num)' in asm, (t, s)
        for c in (0, 127): assert f'{c*1024} neutralIV106W02QSU_{lab(t,s)} neutralIV106W02QSU_CZ neutralIV106W02QSU_{lab(t,s+1)} {cm_[c]}' in files[f'ContrastFull{t.upper()}S{s:02d}Chunk{c:03d}']
        if fixed:
            assert 'first' not in fam and f'Family' in fam and files[f'ContrastFull{t.upper()}S{s:02d}Assembly'].startswith(f'import WeilDefect.Arithmetic.{pre}ContrastFull{t.upper()}S{s:02d}Family\n\n')
            assert all(f'· exact neutralIV106W02QCF_{t}s{s:02d}chunk{c:03d}' in fam for c in range(128))
        A, E = outp, R; Es.append(R)
    ch = files[f'ContrastFull{t.upper()}Chain']
    assert all(f' {Es[s]} _ {Es[s+1]} (by norm_num)' in ch for s in range(L))
    rec[f'{t}_E18'] = Es[-1]
    if t == 'r':
        i = next(i for i in range(M) if (Pp * ms[i]) % Dd != 0)
        assert f'scanOne neutralIV106W02QCF_rN {M} {i} (by decide)' in files['ContrastFullRInput']
        assert 'neutralIV106W02QFX_contrast neutralIV106W02QAC_refined_Qdata' in files['ContrastFullRInput']
# 6. Proof forms.
for t in ('ContrastFullRInAll', 'ContrastFullTableAll'):
    assert 'first' not in files[t]
assert 'hf.trans (by rw [neutralIV106W02QCF_rE0])' in files['ContrastFullRInAll']
# 7. Reused jobs: every source built by a passed job of runs 52011542967, 52032522159 and 52045222320 is regenerated byte-identical.
nre = 0; reused = []
for run in ('52011542967', '52032522159', '52045222320'):
    for zp in sorted((lane / 'evidence' / f'contrast_full_{run}').glob('*.zip')):
        Z = zipfile.ZipFile(zp)
        if 'staging/disposition.txt' not in Z.namelist() or Z.read('staging/disposition.txt').decode() != 'CANDIDATE_CONTRAST_FULL_JOB\n': continue
        reused.append(zp.stem); m = json.loads(Z.read('staging/measurements.json'))
        for k, v in m.items():
            if k.endswith('_build'): assert sha(text(k[:-6]).encode()) == v['source_sha256'], k; nre += 1
assert len(reused) == len(set(reused)) == 51 and not set(reused) & set(FIXED) and set(reused) | set(FIXED) == {j for j in plan if not j.endswith('chain')}, sorted(reused)
for j in ('cd12', 'rd15'):
    lab = {'cd12': 'CFc12', 'rd15': 'CFr15'}[j]; a, b = plan[j]['modules'], plan[j + 'h']['modules']
    assert len(a) == 136 and len(b) == 137 and plan[j + 'h']['upstream'] == [j] and f'ScaleData{lab}' in b and not set(a) & set(b)
rec.update(reused_jobs=len(reused), reused_sources_match_native=nre)
small = {'CZ', 'CFc12', 'CFc17', 'CFr14', 'CFr15', 'CFr17'}
for n in exp:
    mm = re.fullmatch(r'ScaleData(CZ|CSa|CSb|CF[cr]\d\d)(\d\d|B\d{3})', n)
    if mm: assert (mm.group(2).startswith('B')) == (mm.group(1) in small), n
rec['result'] = 'PASS_STATIC_PFA_15'
out.write_text(json.dumps(rec, indent=1, sort_keys=True) + '\n'); print(rec)
