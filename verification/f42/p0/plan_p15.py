#!/usr/bin/env python3
"""P15 deterministic production partition; no numerical admission."""
import json,sys
from pathlib import Path
N=242
def key(k,i,j): return (k,i,j)
def require(p,msg):
    if not p: raise ValueError(msg)
def coordinates(i,j):
    yield ("HD",i,j)
    if j>=i: yield ("A",j,i)
def build():
    universe={("HD",i,j) for i in range(N) for j in range(N)}
    universe|={("A",i,j) for i in range(N) for j in range(i+1)}
    complete=[0,1,6,7,8,9]
    admitted={c for i in complete for j in range(N) for c in coordinates(i,j)}
    admitted|={c for i in [2,3,4,5,10,11,12,13] for j in range(8,16) for c in coordinates(i,j)}
    ids=[i for i in range(N) if i not in complete]
    groups=[ids[i:i+4] for i in range(0,len(ids),4)]
    tiles=[]
    for g in groups:
        for b in range(31):
            js=list(range(8*b,min(8*b+8,N)))
            products=[]
            for i in g:
                for kind in ("HD","A"):
                    allcoords=[(kind,i,j) if kind=="HD" else (kind,j,i) for j in js]
                    missing=[c for c in allcoords if c in universe and c not in admitted]
                    if missing:
                        products.append(dict(kind=kind,index=i,required=missing,padding=len(js)-len(missing)))
            if products:
                tiles.append(dict(module=f"P15Tile{g[0]:03d}C{b:03d}",row_module=f"P15Rows{g[0]:03d}",column_module=f"P15Column{b:03d}",indices=g,block=b,positions=js,products=products))
    return universe,admitted,groups,tiles
def validate(universe,admitted,tiles):
    seen=set()
    names=set()
    for t in tiles:
        require(t["module"] not in names,"duplicate module")
        names.add(t["module"])
        for p in t["products"]:
            for c in p["required"]:
                c=tuple(c)
                require(c in universe and c not in admitted and c not in seen,"invalid or duplicate coordinate")
                seen.add(c)
    require(seen==universe-admitted,"missing coordinate")
    return len(seen)
def main():
    u,a,g,t=build()
    remaining=validate(u,a,t)
    # Negative controls: duplicate and omitted tile must fail.
    for bad in (t+[t[0]],t[1:]):
        try: validate(u,a,bad)
        except ValueError: pass
        else: raise AssertionError("negative control accepted")
    stats=dict(universe=len(u),admitted=len(a),remaining=remaining,row_groups=len(g),column_capsules=31,tiles=len(t),packed_equalities=sum(len(x["products"]) for x in t),padding=sum(p["padding"] for x in t for p in x["products"]))
    require(list(stats.values())==[87967,2987,84980,59,31,1827,11078,812],"unexpected inventory")
    out=Path(sys.argv[1]);out.write_text(json.dumps(dict(schema="f42-p15-plan-v1",admission=False,stats=stats,tiles=t),indent=2)+"\n")
    print(json.dumps(stats,sort_keys=True))
if __name__=="__main__": main()
