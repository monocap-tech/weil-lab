#!/usr/bin/env python3
"""P28e/f: exact literal row replay, original local bindings, disjoint complete payment fan-in."""
import hashlib,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json,audit
sys.set_int_max_str_digits(0)
root=Path(".lake/build/lib/lean")
out=Path("p28e-evidence");out.mkdir(exist_ok=True)
prior=Path("p28e-restore/receipt.json");pr=json.loads(prior.read_text())
assert pr["status"]=="PASS" and pr["admission"] is False
for stage in pr["restored"].values():
    for m,v in stage["modules"].items():
        assert digest(root/(m+".olean"))==v["object_sha256"]
binding={"shared_restore_sha256":digest(prior),"p28d_binding":pr["binding"]}
def H(b):return hashlib.sha256(b).hexdigest()
def member(z,n):
    xs=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(xs)==1,(n,xs)
    return z.read(xs[0])
p=Path("archives/github-actions-artifact-14472975687.zip")
assert digest(p)=="7c4e6f03364ed0290a54683c5b52688a0478a32ae00625b3e5f6f4231ad54582"
raws={}
with zipfile.ZipFile(p) as z:
    assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
    raw=member(z,"manifest.json")
    assert H(raw)=="efcb46ca6eabeae80d0beb21f8627773d23b71002c26fed82f68f47e56bbf896"
    m=json.loads(raw);assert m["rows"]==242 and m["external_scalar_replay"]=="PASS"
    files={x["file"]:x["sha256"] for x in m["files"]}
    assert len(files)==len(m["files"])==243 and set(files)=={"Params.lean"}|{f"Row{i:03d}.lean" for i in range(242)}
    for n,h in files.items():
        raws[n]=member(z,n);assert H(raws[n])==h
base=Path("WeilDefect/Generated/NF639")
params=raws["Params.lean"].replace(b"import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalScalarPaymentReceipts\n",b"import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalScalarPaymentCore\n")
assert (base/"Params.lean").read_bytes()==params and (base/"Row000.lean").read_bytes()==raws["Row000.lean"]
inv=json.loads(Path("p28c-evidence/column-inventory.json").read_text())
rows=[list(map(int,re.findall(r"\((-?\d+):ℤ\)",raws[f"Row{i:03d}.lean"].decode()))) for i in range(242)]
assert all(len(v)==9 for v in rows)
assert [v[1] for v in rows]==list(map(int,inv["columns"]))
assert all([v[2],v[3],v[4]]==[int(inv[x]) for x in ("total","wMass","yMass")] for v in rows)
binding["scalar_manifest_sha256"]=H(raw)
def header(imports):
    return "".join("import "+x+"\n" for x in imports)+"\nnamespace WeilDefect\nopen Finset\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n"
def finish(body,names):
    return (body+"\n"+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n").encode()
def chain(xs):
    return xs[0]+"Slots" if len(xs)==1 else "("+xs[0]+"Slots ++ "+chain(xs[1:])+")"
def elim(xs,h,indent):
    if len(xs)==1:return indent+f"exact {xs[0]}Sound i {h}\n"
    return indent+f"rcases List.mem_append.mp {h} with hl | hr\n"+indent+f"· exact {xs[0]}Sound i hl\n"+indent+"· "+elim(xs[1:],"hr",indent+"  ").lstrip()
def ids(k):return list(range(16*k,min(16*(k+1),242)))
def groups(k):return [ids(k)[j:j+4] for j in range(0,len(ids(k)),4)]
prop="nf703OriginalCache.fastPayGate nf702OriginalInputs i = true"
def block(xs):
    k=xs[0]//4;mod=f"P28eBlock{k:03d}";p=f"p28eBlock{k:03d}"
    body=header(["P28dRow","P28cParameters"]+[f"WeilDefect.Generated.NF639.Row{i:03d}" for i in xs if i])
    names=[]
    for i in xs:
        if not i: continue
        v=f"nf639Row{i:03d}";t=f"p28eRow{i:03d}"
        for field,goal in [("Defect",f"{v}.defect = nf703OriginalCache.defectNum nf702OriginalInputs {i}"),
                           ("RowMass",f"{v}.rowMass = nf702OriginalInputs.rowMass {i}"),
                           ("B",f"{v}.b = nf703OriginalCache.b {i}"),
                           ("Ay",f"{v}.Ay = nf703OriginalCache.Ay {i}"),
                           ("Dy",f"{v}.Dy = nf703OriginalCache.Dy {i}")]:
            n=t+field;names.append(n)
            body+=f"theorem {n} : {goal} := by\n  decide +kernel\n\n"
        n=t+"Col";names.append(n)
        body+=f"theorem {n} : {v}.col = nf702OriginalInputs.col {i} := by\n  have h : {v}.col = p28dCols {i} := by decide +kernel\n  exact h.trans (p28dColumnSound {i})\n\n"
        for field,label,proof in [("total","Total","p28dTotal"),("wMass","WMass","p28RowWMass"),("yMass","YMass","p28dYMass")]:
            n=t+label;names.append(n)
            body+=f"theorem {n} : {v}.{field} = nf702OriginalInputs.{field} := by\n  have h : {v}.{field} = nf639Row000.{field} := by decide +kernel\n  exact h.trans {proof}\n\n"
        names.extend([t+"Valid",t+"Gate"])
        body+=f"theorem {t}Valid : {v}.Valid nf703OriginalCache nf702OriginalInputs {i} :=\n  ⟨{t}Defect,{t}Col,{t}Total,{t}WMass,{t}YMass,{t}RowMass,{t}B,{t}Ay,{t}Dy⟩\n\n"
        body+=f"theorem {t}Gate : nf703OriginalCache.fastPayGate nf702OriginalInputs {i} = true := by\n  have hg := {v}Check\n  rw [p28ParamS,p28ParamQ,p28ParamT,p28ParamU,p28ParamEH,p28ParamEV,p28ParamR] at hg\n  rw [← {v}.gate_to_ref nf703OriginalCache nf702OriginalInputs {i} {t}Valid]\n  exact hg\n\n"
    body+=f"def {p}Slots : List ℕ := [{', '.join(map(str,xs))}]\n\n"
    body+=f"theorem {p}Sound (i : Fin 242) (hi : i.val ∈ {p}Slots) : {prop} := by\n"
    body+=f"  simp only [{p}Slots, List.mem_cons, List.not_mem_nil, or_false] at hi\n"
    if len(xs)>1:body+="  rcases hi with "+" | ".join(["h"]*len(xs))+"\n"
    for i in xs:
        ind="  · " if len(xs)>1 else "  ";sub="    " if len(xs)>1 else "  ";h="h" if len(xs)>1 else "hi"
        gate=f"p28eRow{i:03d}Gate" if i else "p28dOriginalRow000Gate"
        body+=f"{ind}have he : i = ({i}:Fin 242) := Fin.ext {h}\n{sub}subst i\n{sub}exact {gate}\n"
    names.append(p+"Sound")
    return (mod+".lean",finish(body,names),names,p)
def specs(k):
    blocks=[block(xs) for xs in groups(k)];p=f"p28eShard{k:02d}";mod=f"P28eShard{k:02d}"
    result=[]
    for xs,b in zip(groups(k),blocks):
        for i in xs:
            if i:result.append((str(base/f"Row{i:03d}.lean"),raws[f"Row{i:03d}.lean"],[f"nf639Row{i:03d}Check"]))
        result.append(b[:3])
    leaves=[x[3] for x in blocks]
    body=header([Path(x[0]).stem for x in blocks])+f"def {p}Slots : List ℕ := {chain(leaves)}\n\n"
    body+=f"theorem {p}Sound (i : Fin 242) (hi : i.val ∈ {p}Slots) : {prop} := by\n"
    body+=f"  change i.val ∈ {chain(leaves)} at hi\n"+elim(leaves,"hi","  ")
    result.append((mod+".lean",finish(body,[p+"Sound"]),[p+"Sound"]))
    return result
def start(d,stage):
    d.mkdir(exist_ok=False);rec={"status":"STARTED","admission":False,"stage":stage,"binding":binding,"modules":{}}
    write_json(d/"receipt.json",rec);return rec
def run(cmd,log):
    with log.open("w") as f:
        p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for l in p.stdout:
            print(l,end="",flush=True);f.write(l);f.flush()
        rc=p.wait()
    assert rc==0,(cmd,rc)
def compile(d,spec,rec):
    path,source,names=spec;p=Path(path);o=root/p.with_suffix(".olean");tag=p.stem
    assert not p.exists() and not o.exists()
    p.parent.mkdir(parents=True,exist_ok=True);o.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(source)
    sp=d/"sources"/p;sp.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,sp)
    run(["/usr/bin/time","-o",str(d/(tag+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","240s","lake","env","lean","-o",str(o),str(p)],d/(tag+".log"))
    assert o.is_file() and o.stat().st_size>0
    dest=d/"objects"/o;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,dest)
    assert digest(dest)==digest(o)
    rec["modules"][path]={"source_sha256":digest(p),"object_sha256":digest(o),"axioms":audit(d/(tag+".log"),names)}
    write_json(d/"receipt.json",rec)
    print("P28e module PASS",tag,len(names),flush=True)
def restore(z,spec,rec,d):
    path,source,names=spec;p=Path(path);o=root/p.with_suffix(".olean");tag=p.stem
    v=rec["modules"][path]
    assert member(z,"sources/"+path)==source and H(source)==v["source_sha256"]
    log=d/(tag+".log");log.write_bytes(member(z,tag+".log"));assert audit(log,names)==v["axioms"]
    raw=member(z,"objects/"+str(o));assert H(raw)==v["object_sha256"]
    assert not p.exists() and not o.exists()
    p.parent.mkdir(parents=True,exist_ok=True);o.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(source);o.write_bytes(raw)
mode=sys.argv[1]
if mode=="shard":
    k=int(sys.argv[2]);assert 0<=k<16
    d=out/f"shard{k:02d}";rec=start(d,mode);rec.update(shard=k,slots=ids(k))
    try:
        for spec in specs(k):compile(d,spec,rec)
        rec["status"]="PASS"
    except Exception as e:
        rec.update(status="FAIL",error=str(e));raise
    finally:
        write_json(d/"receipt.json",rec);print("P28e shard",k,rec["status"],flush=True)
elif mode=="terminal":
    d=out/"terminal";rec=start(d,mode)
    try:
        repo=os.environ["GITHUB_REPOSITORY"];rid=os.environ["GITHUB_RUN_ID"]
        arts=json.loads(subprocess.check_output(["gh","api",f"repos/{repo}/actions/runs/{rid}/artifacts?per_page=100"]))["artifacts"]
        jobs=json.loads(subprocess.check_output(["gh","api",f"repos/{repo}/actions/runs/{rid}/jobs?per_page=100"]))["jobs"]
        received={};seen=[]
        for k in range(16):
            aa=[a for a in arts if a["name"]==f"f42-p28e-shard-{k}" and not a["expired"]];assert len(aa)==1
            jj=[j for j in jobs if j["name"]==f"payment-shard ({k})"];assert len(jj)==1 and jj[0]["conclusion"]=="success"
            a=aa[0];pin=a["digest"];assert re.fullmatch(r"sha256:[0-9a-f]{64}",pin)
            path=d/f"{k:02d}.zip"
            with path.open("wb") as f:subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{a['id']}/zip"],stdout=f,check=True)
            assert "sha256:"+digest(path)==pin
            with zipfile.ZipFile(path) as z:
                assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
                raw=member(z,"receipt.json");q=json.loads(raw)
                assert q["status"]=="PASS" and q["admission"] is False and q["stage"]=="shard" and q["binding"]==binding
                assert q["shard"]==k and q["slots"]==ids(k)
                expected=specs(k);assert set(q["modules"])=={x[0] for x in expected}
                logs=d/f"shard{k:02d}";logs.mkdir()
                for spec in expected:restore(z,spec,q,logs)
                received[str(k)]={"artifact":a["id"],"sha256":pin,"receipt_sha256":H(raw),"slots":q["slots"],"modules":q["modules"]}
                seen+=q["slots"]
        assert seen==list(range(242))
        rec.update(received=received,slots=seen);write_json(d/"receipt.json",rec)
        leaves=[f"p28eShard{k:02d}" for k in range(16)]
        body=header([f"P28eShard{k:02d}" for k in range(16)])
        body+=f"def p28eAllSlots : List ℕ := {chain(leaves)}\n\n"
        body+="theorem p28eSlotsExact : p28eAllSlots = List.range 242 := by\n  decide +kernel\n\n"
        body+=f"theorem p28eAllRows (i : Fin 242) : {prop} := by\n  have hi : i.val ∈ List.range 242 := List.mem_range.mpr i.isLt\n  rw [← p28eSlotsExact] at hi\n  change i.val ∈ {chain(leaves)} at hi\n"+elim(leaves,"hi","  ")
        body+="\ntheorem p28fOriginalFastPayCheck : nf703OriginalCache.fastPayCheck nf702OriginalInputs = true := by\n  unfold NF626CenterCache.fastPayCheck\n  simp only [Bool.and_eq_true]\n  exact ⟨p28OriginalParameterGate, List.all_eq_true.mpr (fun i _ => p28eAllRows i)⟩\n"
        names=["p28eSlotsExact","p28eAllRows","p28fOriginalFastPayCheck"]
        compile(d,("P28fTerminal.lean",finish(body,names),names),rec);rec["status"]="PASS"
    except Exception as e:
        rec.update(status="FAIL",error=str(e));raise
    finally:
        write_json(d/"receipt.json",rec);print("P28f terminal",rec["status"],flush=True)
else:raise ValueError(mode)
