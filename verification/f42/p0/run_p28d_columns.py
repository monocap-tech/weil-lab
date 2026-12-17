#!/usr/bin/env python3
"""P28d: bounded exact column-mass shards, complete fan-in, two shared masses, row-zero closure."""
import hashlib,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json,audit
sys.set_int_max_str_digits(0)
root=Path(".lake/build/lib/lean")
parent=Path("p28c-evidence")
out=Path("p28d-evidence");out.mkdir(exist_ok=True)
inv=parent/"column-inventory.json";data=json.loads(inv.read_text())
assert data["admission"] is False
cols=list(map(int,data["columns"]))
assert len(cols)==242 and all(x>=0 for x in cols) and sum(cols)==int(data["total"])
assert json.loads((parent/"c2-restore.json").read_text())["status"]=="PASS"
candidate=parent/"P28Row000.lean";assert digest(candidate)==json.loads((parent/"p28a-receipt.json").read_text())["candidate_sha256"]
binding={"inventory_sha256":digest(inv),"candidate_sha256":digest(candidate),"restore_sha256":digest(parent/"restore.json"),"c2_restore_sha256":digest(parent/"c2-restore.json")}
def ids(k): return list(range(16*k,min(16*(k+1),242)))
def groups(k): return [ids(k)[i:i+4] for i in range(0,len(ids(k)),4)]
def header(imports):
    return "".join("import "+x+"\n" for x in imports)+"\nnamespace WeilDefect\nopen Finset\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n"
def finish(body,names):
    return body+"\n"+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n"
def lit(n): return f"({n}:ℤ)"
def shared():
    body=header(["WeilDefect.Generated.NF702Inputs.Data","WeilDefect.Arithmetic.ActualZetaOriginalPhysicalIntegerPayments"])
    body+="def p28dCols (i : Fin 242) : ℤ := (#[\n  "+",\n  ".join(map(lit,cols))+"\n] : Array ℤ)[i.val]!\n"
    return finish(body,[])
prop="p28dCols i = nf702OriginalInputs.col i"
def block(xs):
    k=xs[0]//4;mod=f"P28dBlock{k:03d}";p=f"p28dBlock{k:03d}"
    body=header(["P28dShared"]);names=[]
    for i in xs:
        n=f"p28dCol{i:03d}";names.append(n)
        body+=f"theorem {n} : p28dCols ({i}:Fin 242) = nf702OriginalInputs.col ({i}:Fin 242) := by\n  decide +kernel\n\n"
    body+=f"def {p}Slots : List ℕ := [{', '.join(map(str,xs))}]\n\n"
    body+=f"theorem {p}Sound (i : Fin 242) (hi : i.val ∈ {p}Slots) : {prop} := by\n"
    body+=f"  simp only [{p}Slots, List.mem_cons, List.not_mem_nil, or_false] at hi\n"
    if len(xs)>1: body+="  rcases hi with "+" | ".join(["h"]*len(xs))+"\n"
    for i in xs:
        ind="  · " if len(xs)>1 else "  "
        sub="    " if len(xs)>1 else "  "
        h="h" if len(xs)>1 else "hi"
        body+=f"{ind}have he : i = ({i}:Fin 242) := Fin.ext {h}\n{sub}subst i\n{sub}exact p28dCol{i:03d}\n"
    names.append(p+"Sound")
    return mod,finish(body,names),names,p
def chain(xs):
    return xs[0]+"Slots" if len(xs)==1 else "("+xs[0]+"Slots ++ "+chain(xs[1:])+")"
def elim(xs,h,indent):
    if len(xs)==1: return indent+f"exact {xs[0]}Sound i {h}\n"
    return indent+f"rcases List.mem_append.mp {h} with hl | hr\n"+indent+f"· exact {xs[0]}Sound i hl\n"+indent+"· "+elim(xs[1:],"hr",indent+"  ").lstrip()
def shard(k):
    blocks=[block(xs) for xs in groups(k)];p=f"p28dShard{k:02d}";mod=f"P28dShard{k:02d}"
    leaves=[x[3] for x in blocks]
    body=header([x[0] for x in blocks])+f"def {p}Slots : List ℕ := {chain(leaves)}\n\n"
    body+=f"theorem {p}Sound (i : Fin 242) (hi : i.val ∈ {p}Slots) : {prop} := by\n"
    body+=f"  change i.val ∈ {chain(leaves)} at hi\n"+elim(leaves,"hi","  ")
    return [(x[0],x[1],x[2]) for x in blocks]+[(mod,finish(body,[p+"Sound"]),[p+"Sound"])]
def run(cmd,log):
    with log.open("w") as f:
        p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for l in p.stdout:
            print(l,end="",flush=True);f.write(l);f.flush()
        rc=p.wait()
    assert rc==0,(cmd,rc)
def compile(d,mod,source,names,rec):
    p=Path(mod+".lean");o=root/p.with_suffix(".olean")
    assert not p.exists() and not o.exists()
    p.write_text(source);shutil.copy2(p,d/p.name)
    run(["/usr/bin/time","-o",str(d/(mod+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","180s","lake","env","lean","-o",str(o),str(p)],d/(mod+".log"))
    assert o.is_file() and o.stat().st_size>0
    dest=d/o;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,dest)
    assert digest(dest)==digest(o)
    rec["modules"][mod]={"source_sha256":digest(p),"object_sha256":digest(o),"axioms":audit(d/(mod+".log"),names)}
    write_json(d/"receipt.json",rec)
    print("P28d module PASS",mod,len(names),flush=True)
def start(d,stage):
    d.mkdir(exist_ok=False);rec={"status":"STARTED","admission":False,"stage":stage,"binding":binding,"modules":{}}
    write_json(d/"receipt.json",rec);return rec
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(a)==1,(n,a)
    return z.read(a[0])
def restore_module(z,mod,source,names,rec,d):
    p=Path(mod+".lean");o=root/p.with_suffix(".olean");v=rec["modules"][mod]
    assert member(z,p.name)==source.encode()
    assert hashlib.sha256(source.encode()).hexdigest()==v["source_sha256"]
    log=d/(mod+".log");log.write_bytes(member(z,mod+".log"))
    assert audit(log,names)==v["axioms"]
    raw=member(z,str(o));assert hashlib.sha256(raw).hexdigest()==v["object_sha256"]
    if p.exists() or o.exists():
        assert p.is_file() and o.is_file() and p.read_bytes()==source.encode() and digest(o)==v["object_sha256"]
    else:
        p.write_text(source);o.parent.mkdir(parents=True,exist_ok=True);o.write_bytes(raw)
    return v
mode=sys.argv[1]
if mode=="shard":
    k=int(sys.argv[2]);assert 0<=k<16
    d=out/f"shard{k:02d}";rec=start(d,"shard");rec.update(shard=k,slots=ids(k))
    try:
        compile(d,"P28dShared",shared(),[],rec)
        for mod,source,names in shard(k): compile(d,mod,source,names,rec)
        rec["status"]="PASS"
    except Exception as e:
        rec.update(status="FAIL",error=str(e));raise
    finally:
        write_json(d/"receipt.json",rec);print("P28d shard",k,rec["status"],flush=True)
elif mode=="fanin":
    d=out/"fanin";rec=start(d,mode)
    try:
        repo=os.environ["GITHUB_REPOSITORY"];rid=os.environ["GITHUB_RUN_ID"]
        artifacts=json.loads(subprocess.check_output(["gh","api",f"repos/{repo}/actions/runs/{rid}/artifacts?per_page=100"]))["artifacts"]
        jobs=json.loads(subprocess.check_output(["gh","api",f"repos/{repo}/actions/runs/{rid}/jobs?per_page=100"]))["jobs"]
        received={};seen=[]
        for k in range(16):
            name=f"f42-p28d-shard-{k}"
            aa=[a for a in artifacts if a["name"]==name and not a["expired"]];assert len(aa)==1
            jj=[j for j in jobs if j["name"]==f"column-shard ({k})"];assert len(jj)==1 and jj[0]["conclusion"]=="success"
            a=aa[0];pin=a["digest"];assert re.fullmatch(r"sha256:[0-9a-f]{64}",pin)
            path=d/f"{k:02d}.zip"
            with path.open("wb") as f: subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{a['id']}/zip"],stdout=f,check=True)
            assert "sha256:"+digest(path)==pin
            with zipfile.ZipFile(path) as z:
                assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
                q=json.loads(member(z,"receipt.json"))
                assert q["status"]=="PASS" and q["admission"] is False and q["stage"]=="shard"
                assert q["shard"]==k and q["slots"]==ids(k) and q["binding"]==binding
                expected=[("P28dShared",shared(),[])]+shard(k)
                assert set(q["modules"])=={x[0] for x in expected}
                logs=d/f"shard{k:02d}";logs.mkdir()
                for mod,source,names in expected: restore_module(z,mod,source,names,q,logs)
                received[str(k)]={"artifact":a["id"],"sha256":pin,"receipt_sha256":hashlib.sha256(member(z,"receipt.json")).hexdigest(),"slots":q["slots"],"modules":q["modules"]}
                seen+=q["slots"]
        assert seen==list(range(242))
        rec["received"]=received;rec["slots"]=seen;write_json(d/"receipt.json",rec)
        leaves=[f"p28dShard{k:02d}" for k in range(16)]
        body=header([f"P28dShard{k:02d}" for k in range(16)])
        body+=f"def p28dAllSlots : List ℕ := {chain(leaves)}\n\n"
        body+="theorem p28dSlotsExact : p28dAllSlots = List.range 242 := by\n  decide +kernel\n\n"
        body+=f"theorem p28dColumnSound (i : Fin 242) : {prop} := by\n  have hi : i.val ∈ List.range 242 := List.mem_range.mpr i.isLt\n  rw [← p28dSlotsExact] at hi\n  change i.val ∈ {chain(leaves)} at hi\n"+elim(leaves,"hi","  ")
        body+="\ntheorem p28dCols_eq : p28dCols = nf702OriginalInputs.col := funext p28dColumnSound\n"
        names=["p28dSlotsExact","p28dColumnSound","p28dCols_eq"]
        compile(d,"P28dFanIn",finish(body,names),names,rec);rec["status"]="PASS"
    except Exception as e:
        rec.update(status="FAIL",error=str(e));raise
    finally:
        write_json(d/"receipt.json",rec);print("P28d fanin",rec["status"],flush=True)
elif mode in ("totals","row"):
    d=out/mode;rec=start(d,mode)
    try:
        prior=out/("fanin" if mode=="totals" else "totals")/"receipt.json"
        q=json.loads(prior.read_text());assert q["status"]=="PASS" and q["binding"]==binding
        rec["parent_sha256"]=digest(prior)
        if mode=="totals":
            body=header(["P28dFanIn","WeilDefect.Generated.NF639.Row000"])
            body+="""
theorem p28dLiteralTotal : nf639Row000.total = ∑ i : Fin 242, p28dCols i := by
  decide +kernel

theorem p28dLiteralYMass : nf639Row000.yMass =
    neutralNF626Dot (fun j => |nf702OriginalInputs.y j|) p28dCols := by
  decide +kernel

theorem p28dTotal : nf639Row000.total = nf702OriginalInputs.total := by
  simpa only [NF626ScaledInputs.total, ← p28dCols_eq] using p28dLiteralTotal

theorem p28dYMass : nf639Row000.yMass = nf702OriginalInputs.yMass := by
  simpa only [NF626ScaledInputs.yMass, ← p28dCols_eq] using p28dLiteralYMass
"""
            names=["p28dLiteralTotal","p28dLiteralYMass","p28dTotal","p28dYMass"];mod="P28dTotals"
        else:
            body=header(["P28dTotals","P28c2Assembly"])
            body+="""
theorem p28dOriginalRow000Valid : nf639Row000.Valid nf703OriginalCache nf702OriginalInputs 0 :=
  p28Row000Valid p28dTotal p28dYMass

theorem p28dOriginalRow000Gate : nf703OriginalCache.fastPayGate nf702OriginalInputs 0 = true :=
  p28Row000Gate p28dTotal p28dYMass
"""
            names=["p28dOriginalRow000Valid","p28dOriginalRow000Gate"];mod="P28dRow"
        compile(d,mod,finish(body,names),names,rec);rec["status"]="PASS"
    except Exception as e:
        rec.update(status="FAIL",error=str(e));raise
    finally:
        write_json(d/"receipt.json",rec);print("P28d",mode,rec["status"],flush=True)
else: raise ValueError(mode)
