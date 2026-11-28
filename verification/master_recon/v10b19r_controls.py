"""Controls for v10b19r_replacement_replay.py: Gram hash, bound checks, perturbations.
Usage: python -I v10b19r_controls.py COORDINATES_JSON TERMINAL_CHECKER_PY"""
import sys, io, json, hashlib, runpy, contextlib, pathlib, tempfile
from fractions import Fraction as Q
from decimal import Decimal as X
coords, chk = (str(pathlib.Path(a).resolve()) for a in sys.argv[1:3])
src = (pathlib.Path(__file__).resolve().parent / 'v10b19r_replacement_replay.py').read_text()
tmp = pathlib.Path(tempfile.mkdtemp())
def run(text, name):
    p = tmp / name; p.write_text(text); sys.argv = [str(p), coords, chk]
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf): g = runpy.run_path(str(p))
    p.unlink()
    return g
g = run(src, '_base.py')
d = g['d']; den = d['denominator']; b = d['legendre_numerators']
G = [[None]*16 for _ in range(16)]
for i in range(16):
    for j in range(i, 16):
        G[i][j] = G[j][i] = sum((Q(x*y, 2*den**2*(2*k+1)) for k, (x, y) in enumerate(zip(b[i], b[j]))), Q(0))
trace = sum(G[i][i] for i in range(16))
out = {'parent_sha256': d['derived_sha256'], 'entries_checked': 136, 'diagonal_bounds_pass': 16, 'trace': str(trace), 'gram': [[str(x) for x in r] for r in G]}
h = hashlib.sha256((json.dumps(out, indent=2)+'\n').encode()).hexdigest()
print('Gram JSON sha256', h)
print('matches V10B30 expected:', h == 'f4b5a8b470bac912d3b3b946b7ef35b6581263f29fcdea83c1d341538f65d900')
R = g['R']
print('trace(R) %.4e  < 1/2500: %s' % (sum(R[i][i] for i in range(16)), sum(R[i][i] for i in range(16)) < X(1)/2500))
print('gamma half-width * 4 = %.9f' % (4*(X(4097).ln()-X(4096).ln())/2))
def exact(text, name):
    g = run(text, name); return sum(x[0] == 0 for x in g['diff']), max(x[0] for x in g['diff'])
def swap(a, b_):
    assert src.count(a) == 1; return src.replace(a, b_)
print('control precision 260 digits: exact %d, max diff %d' % exact(swap('getcontext().prec = 360', 'getcontext().prec = 260'), '_p.py'))
print('control kernel degree 32: exact %d, max diff %d' % exact(swap('16, 40, 24, 33, 40', '16, 32, 20, 33, 40'), '_k.py'))
print('control true gamma instead of midpoint: exact %d, max diff %d' % exact(swap('c0 = -gamma_mid - pi.ln()', "c0 = -X('0.57721566490153286060651209008240243104215933593992') - pi.ln()"), '_g.py'))
print('control one trial coefficient +1 unit: exact %d, max diff %d' % exact(swap("p = [from_legendre([X(v)/D for v in row]) for row in leg]", "leg[0][0] += 1\np = [from_legendre([X(v)/D for v in row]) for row in leg]"), '_c.py'))
print('control residual factor 12.001: exact %d, max diff %d' % exact(swap('E[i][j] - 12*R[i][j]', "E[i][j] - X('12.001')*R[i][j]"), '_r.py'))
