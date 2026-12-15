"""C27.06 sampled subtotal audit against 998388288e86057bff3d2ae8d4cfd588c4de5139.
Trust the admitted shell and directed moment intervals. Independently bound
the scalar formula in moments.py. E in coarse_recovery_vector.py is S|Z|^2.
The pole transfer already in V stays inside the rank-corrected subtraction.
Add the global energy once, outside the grid sum. No continuum inference.
"""
import hashlib
import json
from fractions import Fraction as F
from pathlib import Path

if not __debug__:
    raise RuntimeError("Assertions required")

def read(name, digest):
    raw = Path(__file__).with_name(name).read_bytes()
    assert hashlib.sha256(raw).hexdigest() == digest
    return json.loads(raw)

r = read("c27_06_parallel_final_receipt.json",
         "c0bf01f3204de3cc2ae65fe183424c855c415f70885421dceb45dd988c948dfd")
assert r["combined_coverage"] == 8194 and r["no_proposition_promotion"]
# Alternating series for exp(-Qh/64), then five exact squarings.
x = F(8192*11, 64*3325)
assert 0 < x < 1
term = total = F(1)
for j in range(1, 50):
    term *= -x/j
    total += term
lo, hi = total**32, (total-term)**32
assert 0 < lo < hi < 1
P = 10**40
for name, digest, expected in [
    ("coarse", "70d0dd5a8c414f0240bea58e8df5606a9f3f44e054ceb685b327f5e9e1e74399",
     [46455066968209808236863464996, 46456516563637754601742801388]),
    ("refined", "b9eae2e2153ab4bb77fd7ac8223291a28841c0621af84d4d166203ef2d89c324",
     [50764324966067625382889822818, 50765774897212622157953920555]),
]:
    w = r["witnesses"][name]
    assert w["cumulative"] == 4097 and w["remaining"] == 0
    m = read(f"moments_{name}_summary.jsonl", digest)
    assert m["name"] == name and int(m["scale"]) == P
    a, b = m["pole_minus_plus"]
    products = [F(2*int(u)*int(v), P*P) for u in a for v in b]
    image = [F(int(v), P) for v in m["pole_plus_leading_image"]]
    assert 0 < image[0] <= min(products)/(1-lo) <= max(products)/(1-hi) <= image[1]
    outer = [F(int(u), int(v)) for u,v in w["weighted_outer_margin"]]
    assert outer[0] <= outer[1] < 0
    result = [(u+v)*P for u,v in zip(outer, image)]
    assert result == expected and 0 < result[0] <= result[1]
    print(name, expected, "/", P)
print("Sampled subtotal only. Preserve original holds:", r["holds"])
