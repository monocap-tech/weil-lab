"""IV106 Q01 PFA 11: static checks for the contrast seam probe final-job rerun.
Usage: python3 -I pfa11_verify.py <lane_copy> <witness_zip> <pilot_zip> <scratch> <out.json>. No Lean."""
import ast, hashlib, json, pathlib, re, subprocess, sys, zipfile
P = pathlib.Path
lane, wz, pz, scratch, out = (P(x).resolve() for x in sys.argv[1:6]); assert not scratch.exists()
pre = 'ActualZetaIV106W02EnergyQ01'; Pp = 10**40; Dd = 2**87; N = 262144; L = 18; M = 21280; T = 4849626
exp = json.loads((lane / 'FFT_CONTRAST_PROBE_EXPECTED_NAMES.json').read_text())
rec = {}
def blob(b): return hashlib.sha1(b'blob ' + str(len(b)).encode() + b'\0' + b).hexdigest()
# 1. Pins in the dormant workflow match the lane files; every non-glob sparse path exists.
wf = (lane / 'FFT_CONTRAST_PROBE_FINAL_RERUN_WORKFLOW_DORMANT.yml').read_text()
pins = re.findall(r'test "\$\(git hash-object "\$d/([^"]+)"\)" = ([0-9a-f]{40})', wf)
assert len(pins) == 18, len(pins)
for f, h in pins: assert blob(((lane / f) if (lane / f).exists() else (lane.parent / f)).read_bytes()) == h, f
sparse = sorted(set(re.findall(r'^            (/verification/\S+)$', wf, re.M)))
repo = lane.parents[4]
for s in sparse:
    if '*' in s: assert list(repo.glob(s.lstrip('/'))), s
    else: assert (repo / s.lstrip('/')).is_file(), s
rec['pins'] = len(set(pins)); rec['sparse_paths'] = len(sparse)
# 2. The generator is deterministic: two runs, byte-identical sources.
srcs = []
for k in ('a', 'b'):
    d = scratch / k
    subprocess.run([sys.executable, str(lane / 'generate_fft_production_staging.py'), str(wz), str(d), str(scratch / f'st_{k}.json')], check=True, capture_output=True)
    subprocess.run([sys.executable, str(lane / 'generate_fft_contrast_probe.py'), str(wz), str(d), str(scratch / f'cp_{k}.json')], check=True, capture_output=True)
    (d / (pre + 'ProductionCore.lean')).write_bytes((lane / (pre + 'ProductionCore.lean')).read_bytes())
    srcs.append({p.stem[len(pre):]: p.read_bytes() for p in d.glob('*.lean')})
assert srcs[0] == srcs[1]
files = {n: b.decode() for n, b in srcs[0].items()}
rec['deterministic_sources'] = len(files)
# 3. Manifest, forbidden tokens, imports, job partition.
assert len(exp) == 377 and sum(map(len, exp.values())) == 419
for n, names in exp.items():
    assert re.findall(r'^theorem (\w+)\b', files[n], re.M) == names, n
    assert not re.search(r'\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|ofReduceBool)\b', files[n]), n
allnames = [x for v in exp.values() for x in v]; assert len(allnames) == len(set(allnames))
imp = {n: re.findall(r'^import WeilDefect\.Arithmetic\.' + pre + r'(\w+)\s*$', files[n], re.M) for n in exp}
assert sorted({d for v in imp.values() for d in v if d not in exp}) == ['FixedWitnessAdapter', 'ScaleCore']
sys.argv = ['x']
def owner(n):
    if re.fullmatch(r'ScaleDataCS[ad](\d\d|G\d\d)?', n): return 's0'
    if re.fullmatch(r'ScaleDataCSb(\d\d|G\d\d)?', n): return 's1'
    if re.fullmatch(r'ScaleDataProdZ(\d\d)?|ContrastSeamS00(Chunk\d{3}|Assembly)', n): return 'chunks'
    if re.fullmatch(r'ProductionCore|ProdRadii|ContrastSeam(In\d\d|InAll|Load)', n): return 'final'
    raise AssertionError(n)
rank = {'s0': 0, 's1': 0, 'chunks': 1, 'final': 2}
for n, ds in imp.items():  # a job imports only its own or earlier jobs' modules
    for d in ds:
        if d in exp: assert rank[owner(d)] <= rank[owner(n)] and (owner(d) == owner(n) or rank[owner(d)] < rank[owner(n)]), (n, d)
count = {}
for n in exp: count[owner(n)] = count.get(owner(n), 0) + 1
assert count == {'s0': 82, 's1': 81, 'chunks': 146, 'final': 68}, count
rec['jobs'] = count; rec['names'] = 419; rec['new_names'] = 419 - len(exp['ProductionCore']) - len(exp['ProdRadii'])
for n in exp:
    if n.startswith('ScaleDataCS'): assert re.findall(r'^(\w+ )?def ', files[n], re.M) and not re.search(r'^def ', files[n], re.M), n  # all noncomputable
# 4. Independent data: parse the contrast rows from the archive by following the ++ definition.
src_txt = zipfile.ZipFile(wz).read('qwitness/' + pre + 'WitnessMass.lean').decode()
names = re.search(r'^def neutralIV106W02QAC_coarse_Qdata : .*? := (.*)$', src_txt, re.M).group(1).split(' ++ ')
rows = []
for nm in names: rows += ast.literal_eval(re.search(r'^private def ' + re.escape(nm) + r' : .*? := (\[.*\])$', src_txt, re.M).group(1))
assert len(rows) == 665 and all(len(r) == 32 for r in rows)
ms = [m for r in rows for m in r]; assert len(ms) == M
rev = lambda i: int(format(i, '018b')[::-1], 2)
S0 = [((Pp * ms[rev(i)]) // Dd, 0) if rev(i) < M else (0, 0) for i in range(N)]
def state(label):
    vals = {}
    pat = r'^noncomputable def neutralIV106W02QSU_data' + label + r'(\d{3})_(\d\d) : List QGSPoint := \[\n(.*?)\n\]'
    for n, t in files.items():
        if re.fullmatch(f'ScaleData{label}\\d\\d', n):
            for k, tt, body in re.findall(pat, t, re.M | re.S):
                vals[(int(k), int(tt))] = [(int(x), int(y)) for x, y in re.findall(r'\((-?\d+),(-?\d+)\)', body)]
    assert len(vals) == 256 * 16
    out = []
    for k in range(256):
        for t in range(16):
            v = vals[(k, t)]; assert len(v) == 64; out += v
    return out
A = state('CSa'); assert A == S0
sz = lambda p: abs(p[0]) + abs(p[1])
S1 = [None] * N
for t in range(N // 2):  # stage 0, h=1, twiddle index 0 = (10^40, 0): exact identity multiply
    u, v = 2 * t, 2 * t + 1
    y = ((S0[v][0] * Pp) // Pp, (S0[v][1] * Pp) // Pp)
    S1[u] = (S0[u][0] + y[0], S0[u][1] + y[1]); S1[v] = (S0[u][0] - y[0], S0[u][1] - y[1])
assert state('CSb') == S1
B = max(map(sz, S0)); R = 2 * 1 + (T * (B + 1) + Pp - 1) // Pp + 2
mx = [max(max(sz(S0[2 * t]), sz(S0[2 * t + 1])) for t in range(c * 1024, (c + 1) * 1024)) for c in range(128)]
asm = files['ContrastSeamS00Assembly']
assert f'[{",".join(map(str, mx))}].getD c.val 0' in asm and f' {B} {R} (by decide) (by norm_num)' in asm
for c in range(128): assert f'{c*1024} neutralIV106W02QSU_CSa neutralIV106W02QSU_ProdZ neutralIV106W02QSU_CSb {mx[c]}' in files[f'ContrastSeamS00Chunk{c:03d}']
rec.update(S0_nonzero=sum(p != (0, 0) for p in S0), S1_nonzero=sum(p != (0, 0) for p in S1), B0=B, E1=R)
# 5. Twiddle anchor: the admitted ProdZ entry 0 is (10^40, 0).
z0 = re.search(r'neutralIV106W02QSU_dataProdZ00_00 : List QGSPoint := \[\n  \((-?\d+),(-?\d+)\)', files['ScaleDataProdZ00'])
assert (int(z0.group(1)), int(z0.group(2))) == (Pp, 0)
# 6. Dense comparison block equals the admitted pilot's ScaleDataPA1300 points.
adm = zipfile.ZipFile(pz).read('staging/sources/' + pre + 'ScaleDataPA1300.lean').decode()
pts = lambda t: [(int(x), int(y)) for x, y in re.findall(r'^\s+\((-?\d+),(-?\d+)\),?$', t, re.M)]
assert pts(adm) == pts(files['ScaleDataCSd00']) and len(pts(adm)) == 1024
rec['dense_block_matches_admitted_PA1300'] = True
# 7. Proof forms: stage-zero binder form and input checks as admitted.
assert 'hf.trans (by rw [neutralIV106W02QPS_E0C])' in files['ContrastSeamInAll']
ia = files['ContrastSeamInAll']
assert 'first' not in ia and ia.count('· exact neutralIV106W02QCS_in') == 272 and ia.count('· exact neutralIV106W02QCS_inGroup') == 16
for g in range(16):
    blk = ia.split(f'theorem neutralIV106W02QCS_inGroup{g:02d} :')[1].split('theorem ')[0]
    assert [int(x) for x in __import__('re').findall(r'· exact neutralIV106W02QCS_in(\d{3})\n', blk)] == list(range(16 * g, 16 * g + 16)), g
# Upstream jobs' regenerated sources equal the native source digests of run 51975342735.
for j in ('s0', 's1', 'chunks'):
    meas = json.loads(zipfile.ZipFile(lane / 'evidence' / f'run_51975342735_{j}.zip').read('staging/measurements.json'))
    for k, v in meas.items():
        if k.endswith('_build'): assert hashlib.sha256(srcs[0][k[:-6]]).hexdigest() == v['source_sha256'], k
rec['upstream_sources_match_run_51975342735'] = True
assert files['ContrastSeamIn00'].count('simp only [neutralIV106W02QPS_perm]\n  decide +kernel') == 4
rec['result'] = 'PASS_STATIC_PFA_11'
out.write_text(json.dumps(rec, indent=1, sort_keys=True) + '\n'); print(rec)
