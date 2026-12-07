#!/usr/bin/env python3
"""P18a: route every complementary coordinate to a certified terminal interface.
F40 uses the reconstructed P18c packed terminal interfaces."""
import json,sys
from pathlib import Path
from plan_p15 import build,validate
u,a,g,tiles=build();validate(u,a,tiles)
routes={}
def put(c,r):
 assert c in u and c not in routes,(c,r)
 routes[c]=r
for t in tiles:
 for p in t["products"]:
  for c in p["required"]:
   k,i,j=c
   col=j if k=="HD" else i
   put(c,dict(module=t["module"],theorem=f'p15T{t["block"]:03d}{k}{p["index"]:03d}Original',embedding=f'p15C{t["block"]:03d}ix',argument=col-t["positions"][0]))
for c in sorted(a):
 k,i,j=c
 n=i if k=="HD" else j
 col=j if k=="HD" else i
 if n in (0,1):
  b=col//8
  put(c,dict(family="F40-reconstruction",module=f"P15Tile000C{b:03d}",theorem=f"p15T{b:03d}{k}{n:03d}Original",embedding=f"p15C{b:03d}ix",argument=col-8*b))
 elif 6<=n<=9:
  put(c,dict(family="P10",theorem=f'f42p10{k}{n:03d}',argument=col,lower_hypothesis=k=="A"))
 else:
  assert n in (2,3,4,5,10,11,12,13) and 8<=col<16
  put(c,dict(module="P13Tile002005001" if n<6 else "P14Tile010013001",theorem=f'p13{k}{n:03d}Original',embedding="p13ix",argument=col-8))
assert set(routes)==u
unresolved=[c for c,r in routes.items() if r.get("binding")=="UNRESOLVED"]
assert len(unresolved)==0
assert len(routes)-len(unresolved)==87967
out=dict(admission=False,universe=len(u),routed=len(routes)-len(unresolved),unresolved=len(unresolved),row_groups=g,routes=[dict(coordinate=c,**routes[c]) for c in sorted(routes)])
Path(sys.argv[1]).write_text(json.dumps(out,separators=(",",":"))+"\n")
print(json.dumps({k:v for k,v in out.items() if k not in ("routes","row_groups")}))
