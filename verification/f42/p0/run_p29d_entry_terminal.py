#!/usr/bin/env python3
"""P29d: authenticate and restore every direct original entry certificate; assemble universal hentry.
Original prefix 0..47 freshly replayed on identical environment; 194 existing rows reused."""
import hashlib,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
from run_p09_batch import digest,write_json,audit
root=Path(".lake/build/lib/lean")
out=Path("p29d-terminal");out.mkdir(exist_ok=False)
env=Path("p29b-owner-restore/receipt.json");envq=json.loads(env.read_text())
assert envq["status"]=="PASS" and envq["artifact"]==17195960693
binding={"environment_sha256":digest(env),"input_manifest_sha256":digest(Path("WeilDefect/Generated/NF702Inputs/manifest.json")),"bank_manifest_sha256":digest(Path("WeilDefect/Generated/NF690/manifest.json"))}
rec={"status":"STARTED","admission":False,"binding":binding,"received":{},"rows":{},"assembly":{}}
def save():write_json(out/"receipt.json",rec)
save()
bulk=[[0,17208437921,"95138526cbdcc6f4c69c1e17d305b74e70f415ea4acdd6d9d2acc275f06ee0ce"],[1,17209260842,"62db0ca8c6d53be6928eda4a756c311f7203b698e4669bbaa036dc715f0fa425"],[2,17209322368,"b1dbd78998c718c3d412364a8ac76a72cd40042406b41a950422e560aa7380dc"],[3,17210445592,"07a7dadad66968365528a20415f61e130e6a77c8079d4da2cbd840e93aa9a7b4"],[4,17209221608,"cbe36955f76166729d6bc2f0ea3b6d4834a10a3e5774fe5fd21bb9ac86231439"],[5,17208544006,"b00b7fa0356112d955e5209efc7ef45b1906e5036d06eef44291d1ca608353a6"],[6,17208919644,"e0ffd115633472e2b8b7fa999cba00fec42c86f8f1cc85ed9ff4b9c23930aacb"],[7,17208324549,"9802316ca98fcb3b626ac641ca0805f40bd0e5c9c16c96944186deb15f6ade34"],[8,17210562736,"2bca923c1956c03ddc505e6d6c6201a9a27c50bc673e579174c2333bf36360bf"],[9,17209834332,"7d422917979fc87ab7f1dbf57a5309188fa0142f41c068e2c20f95004299d9b7"],[10,17210549408,"84f3868db71d45c51a194328d690d935e0c3fe3af2401b970fb0a7504d9e750f"],[11,17211538230,"861ad65ac8a527e90f0c60e3dde18d30a33a40a337877a6352c5b497d8919c80"],[12,17211198711,"f43731e6871f3ae60db6c7fa674d5b1cca896c61cc8a8a5e8a23458b65c50835"],[13,17212202994,"9891011eec6efd6d31e11b798bffa8adc4bdb8e55b0a8fcb1f7ab4a11d8b82fe"],[14,17211846984,"6b6d3f1a326e041270e312f09cccf754d27a9594990c1aebaefa9a7a165f942c"],[15,17213767918,"951c027aa1f51fafb7a2cdce05342e8585d962775e5805a445ba31a1a81b5319"],[16,17214772066,"dd2a93ec701b4c170f64a58c7e818308c628daa7596e3d9471be9a37c6644d3d"],[17,17213717894,"4f0e9b4b4417d3f86c64681105d52029d5ff632afaf681992f61b8634ba1d079"],[18,17215393499,"b6a4eeb46fa20bbd21293d8c25fe2fef2a219b880bc48f83409e3d9372d0c4ea"],[19,17216625577,"4fca496b74c4250edefc90866c8be8cab6b43cde94ff71c54ec03dde33d578cb"],[20,17217101262,"82fca234511c9375e6fd573ad5b030f408c66cff13445e6f866ca17aaa4166ec"],[21,17215048408,"37828b9a18032e88f2b4164537a23d99ac08b9df906eda0093191db0eac0e2d1"],[22,17215053870,"173f3d0a97602fd6f4d244138e3c18c211f22010f2c5f9e6f4e58e5d4597740a"],[23,17217856752,"2f754571d8e080c7a4972a2c9c65332e704bcb688185fd26a2f2dc698334daad"]]
pilots=[(48,17195429406,"11068c935e28639589a73905ad113a4321f355c27430ed364f025de47815d431"),(121,17196715849,"e5a17281acbe413868405f1f8f360103b73b64abbe84f00acb5a825df613659c"),(241,17196735480,"073419bbfa9b1eecc30f233f5cd671f55e8001d666ce794e3194b1ffe635696c")]
def H(b):return hashlib.sha256(b).hexdigest()
def member(z,n):
    a=[x for x in z.namelist() if x==n or x.endswith("/"+n)]
    assert len(a)==1,(n,a)
    return z.read(a[0])
repo=os.environ["GITHUB_REPOSITORY"]
def api(p):return json.loads(subprocess.check_output(["gh","api",p]))
def fetch(aid,pin):
    p=out/f"{aid}.zip"
    with p.open("wb") as f:subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{aid}/zip"],stdout=f,check=True)
    assert digest(p)==pin
    z=zipfile.ZipFile(p)
    assert len(z.namelist())==len(set(z.namelist())) and z.testzip() is None
    return z
def expected(i):
    t=f"p29bRow{i:03d}";d={}
    for lo in range(0,i+1,4):
        d[f"P29bH{i:03d}C{lo:03d}"]=[f"{t}Entry{j:03d}" for j in range(lo,min(lo+4,i+1))]+[f"{t}H{lo:03d}Sound"]
    d[f"P29bLower{i:03d}"]=[t+"SlotsExact",t+"Lower"]
    d[f"P29bActual{i:03d}"]=[t+"Mixed",t+"Center",t+"Actual"]
    return d
prop=lambda i:f"neutralNF674OriginalRowCheck (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) nf702OriginalInputs.payment {i} = true"
def row(z,i,prefix,aid,sh=None):
    key=str(i);assert key not in rec["rows"]
    raw=member(z,prefix+"/receipt.json");r=json.loads(raw)
    assert r["status"]=="PASS" and r["admission"] is False and r["row"]==i and r["H_entries"]==i+1 and r["V_entries"]==4
    assert r["input_manifest_sha256"]==binding["input_manifest_sha256"] and r["bank_manifest_sha256"]==binding["bank_manifest_sha256"]
    if sh is not None:
        assert r["environment_receipt_sha256"]==binding["environment_sha256"]
        assert sh["receipt_sha256"]==H(raw) and sh["H"]==i+1 and sh["V"]==4 and sh["terminal"]==f"p29bRow{i:03d}Actual"
    names=expected(i);assert set(r["blocks"])==set(names)
    audits=0
    for mod,ns in names.items():
        v=r["blocks"][mod]
        p=Path(mod+".lean");o=root/p.with_suffix(".olean")
        src=member(z,prefix+"/"+p.name);obj=member(z,prefix+"/"+str(o))
        assert H(src)==v["source_sha256"] and H(obj)==v["object_sha256"]
        log=out/"logs"/f"row{i:03d}"/(mod+".log");log.parent.mkdir(parents=True,exist_ok=True)
        log.write_bytes(member(z,prefix+"/"+mod+".log"))
        assert audit(log,ns)==v["axioms"]
        assert re.fullmatch(rb"elapsed=[\d.]+ rss_kb=\d+ exit=0\n?",member(z,prefix+"/"+mod+".time"))
        if mod==f"P29bActual{i:03d}":
            target=f"theorem p29bRow{i:03d}Actual : "+prop(f"({i}:Fin 242)")
            assert "".join(target.split()) in "".join(src.decode().split())
        assert not p.exists() and not o.exists()
        p.write_bytes(src);o.parent.mkdir(parents=True,exist_ok=True);o.write_bytes(obj)
        audits+=len(ns)
    if sh is not None:assert sh["audits"]==audits
    rec["rows"][key]={"artifact":aid,"receipt_sha256":H(raw),"H":i+1,"V":4,"audits":audits,"terminal":f"p29bRow{i:03d}Actual"}
def shard(z,k,slots,aid):
    envraw=member(z,"p29b-owner-restore/receipt.json");assert H(envraw)==binding["environment_sha256"]
    r=json.loads(member(z,"p29c-evidence/shard-receipt.json"))
    assert r["status"]=="PASS" and r["admission"] is False and r["shard"]==k and r["slots"]==slots
    assert r["environment_receipt_sha256"]==binding["environment_sha256"] and set(r["completed"])==set(map(str,slots))
    for i in slots:row(z,i,f"p29c-evidence/row{i:03d}",aid,r["completed"][str(i)])
def accept(aid,pin,label,action):
    with fetch(aid,pin) as z:action(z)
    rec["received"][label]={"artifact":aid,"sha256":pin};save()
    (out/f"{aid}.zip").unlink()
    print("P29d restore PASS",label,len(rec["rows"]),flush=True)
def header(mods):return "".join("import "+m+"\n" for m in mods)+"\nnamespace WeilDefect\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n"
def compile(mod,body,names):
    p=Path(mod+".lean");o=root/p.with_suffix(".olean");assert not p.exists() and not o.exists()
    p.write_text(body+"\n"+"".join("#print axioms "+n+"\n" for n in names)+"end WeilDefect\n")
    shutil.copy2(p,out/p.name)
    log=out/(mod+".log")
    with log.open("w") as f:
        q=subprocess.Popen(["/usr/bin/time","-o",str(out/(mod+".time")),"-f","elapsed=%e rss_kb=%M exit=%x","timeout","--kill-after=15s","300s","lake","env","lean","-o",str(o),str(p)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        for l in q.stdout:print(l,end="",flush=True);f.write(l);f.flush()
        assert q.wait()==0,mod
    assert o.is_file()
    dest=out/o;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(o,dest)
    rec["assembly"][mod]={"source_sha256":digest(p),"object_sha256":digest(o),"axioms":audit(log,names)}
    save()
def chain(xs):return xs[0]+"Slots" if len(xs)==1 else "("+xs[0]+"Slots ++ "+chain(xs[1:])+")"
def elim(xs,h,indent):
    if len(xs)==1:return indent+f"exact {xs[0]}Sound i {h}\n"
    return indent+f"rcases List.mem_append.mp {h} with hl | hr\n"+indent+f"· exact {xs[0]}Sound i hl\n"+indent+"· "+elim(xs[1:],"hr",indent+"  ").lstrip()
try:
    rows=[i for i in range(48,242) if i not in (48,121,241)]
    for k,aid,pin in bulk:accept(aid,pin,f"bulk{k:02d}",lambda z:shard(z,k,rows[8*k:8*(k+1)],aid))
    for i,aid,pin in pilots:
        def pilot(z):
            assert json.loads(member(z,"p29b-owner-restore/receipt.json"))==envq
            row(z,i,"p29b-evidence",aid)
        accept(aid,pin,f"pilot{i:03d}",pilot)
    rid=os.environ["GITHUB_RUN_ID"]
    jobs=api(f"repos/{repo}/actions/runs/{rid}/jobs?per_page=100")["jobs"]
    arts=api(f"repos/{repo}/actions/runs/{rid}/artifacts?per_page=100")["artifacts"]
    for k in range(6):
        a=[a for a in arts if a["name"]==f"f42-p29d-prefix-{k}" and not a["expired"]];assert len(a)==1
        j=[j for j in jobs if j["name"]==f"prefix-shard ({k})"];assert len(j)==1 and j[0]["conclusion"]=="success"
        a=a[0];assert re.fullmatch(r"sha256:[0-9a-f]{64}",a["digest"])
        aid=a["id"];accept(aid,a["digest"][7:],f"prefix{k:02d}",lambda z:shard(z,k,list(range(8*k,8*(k+1))),aid))
    assert set(map(int,rec["rows"]))==set(range(242))
    assert sum(v["H"] for v in rec["rows"].values())==29403 and sum(v["V"] for v in rec["rows"].values())==968
    rec["slots"]=list(range(242));save()
    leaves=[];mods=[]
    for lo in range(0,242,16):
        xs=list(range(lo,min(lo+16,242)));mod=f"P29dGroup{lo:03d}";t=f"p29dGroup{lo:03d}"
        b=header([f"P29bActual{i:03d}" for i in xs])
        b+=f"def {t}Slots : List ℕ := [{', '.join(map(str,xs))}]\n\n"
        b+=f"theorem {t}Sound (i : Fin 242) (hi : i.val ∈ {t}Slots) : {prop('i')} := by\n"
        b+=f"  simp only [{t}Slots, List.mem_cons, List.not_mem_nil, or_false] at hi\n"
        if len(xs)>1:b+="  rcases hi with "+" | ".join(["h"]*len(xs))+"\n"
        for i in xs:
            ind="  · " if len(xs)>1 else "  ";sub="    " if len(xs)>1 else "  ";h="h" if len(xs)>1 else "hi"
            b+=f"{ind}have he : i = ({i}:Fin 242) := Fin.ext {h}\n{sub}subst i\n{sub}exact p29bRow{i:03d}Actual\n"
        compile(mod,b,[t+"Sound"]);mods.append(mod);leaves.append(t)
    b=header(mods)+f"def p29dAllSlots : List ℕ := {chain(leaves)}\n\n"
    b+="theorem p29dEntrySlotsExact : p29dAllSlots = List.range 242 := by\n  decide +kernel\n\n"
    b+=f"theorem p29dOriginalEntryRows (i : Fin 242) : {prop('i')} := by\n  have hi : i.val ∈ List.range 242 := List.mem_range.mpr i.isLt\n  rw [← p29dEntrySlotsExact] at hi\n  change i.val ∈ {chain(leaves)} at hi\n"+elim(leaves,"hi","  ")
    compile("P29dEntryTerminal",b,["p29dEntrySlotsExact","p29dOriginalEntryRows"])
    rec["status"]="PASS"
except Exception as e:rec.update(status="FAIL",error=repr(e));raise
finally:save();print("P29d universal entry",rec["status"],len(rec["rows"]),flush=True)
