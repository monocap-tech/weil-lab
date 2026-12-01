# Recheck the exact scalar budget from the pinned dyadic receipt.
# Usage: python check_image_budget.py path/to/bank_27/dyadic.jsonl
import sys, json, hashlib
from fractions import Fraction as F
raw=open(sys.argv[1],"rb").read()
assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()=="23fc2d6f30d37b2be3af1ac6852aab204cc14333"
rows=[json.loads(x) for x in raw.splitlines()]
assert {r["name"] for r in rows}=={"coarse","refined"}
for r in rows:
    m=[F(int(x),int(r["scale"])) for x in r["max_abs"]]
    assert r["endpoint_count"]==42560 and r["exact_neutral_cells"]==665
    assert m[0]<F(3,2) and m[1]<37 and max(m[2:])<F(53,100)
h=F(11,3325); L=8192*h; d=L-F(11,5)
assert 37+4*F(53,100)<40
assert F(3,2)+40*h/32<2
assert F(5,2)*d>62 and 2*d>5 and F(5,2)*L>5
assert F(27,10)**5>100
B=2*F(22,5)**2*F(10,27)**62*F(100,99)**2
assert B<F(1,10**25)
print(json.dumps({"status":"PASS_CONDITIONAL_RATIONAL_IMAGE_BUDGET","bound":str(B),"upper":"1/10^25"}))
