#!/usr/bin/env python3
"""Check exact probe pins and fixture claims; stage only dormant synthetic source."""
import ast, hashlib, json, pathlib, re, subprocess, sys, zipfile
research,candidate,evidence=map(pathlib.Path,sys.argv[1:])
base=candidate/'verification/iv106/regroup_001/w02_primitive_pole_audit/energy_q01_global_fft_cpass'
prefix='ActualZetaIV106W02EnergyQ01'
pins={
    prefix+'ProbeCore.lean':'3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241',
    prefix+'ProbeFixture.lean':'e68f80c4cf39164265b2385764723292784b95f1',
    prefix+'ProbeEval.lean':'790085f5958174a9b0caa19ea2f572bf7c8893ba',
    prefix+'ProbeCheck.lean':'41ca836ceb07c4d9837b65c0d53e605cb81bda4b',
    'generate_fft_probe_fixture.py':'0fc7b615852ecc00ee2cdef66cd23ebc10f58918',
}
def blob(b):
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def sha(b):
    return hashlib.sha256(b).hexdigest()
def audit(log,names):
    pat=r"'WeilDefect\.(\w+)' depends on axioms: \[([^\]]*)\]"
    noax=r"'WeilDefect\.(\w+)' does not depend on any axioms"
    ms=re.findall(pat,log); ns=re.findall(noax,log)
    assert len(ms)+len(ns)==len(names)==len(set(names))
    assert {m[0] for m in ms}|set(ns)==set(names)
    assert not re.sub(noax,'',re.sub(pat,'',log)).strip()
    assert all({x.strip() for x in a.split(',') if x.strip()}<={'propext','Classical.choice','Quot.sound'} for _,a in ms)
def main():
    evidence.mkdir(parents=True,exist_ok=False)
    receipt=(base/'evidence/run_47653602602_status.txt').read_bytes()
    data=(base/'evidence/run_47653602602.zip').read_bytes()
    digest='dc75442ddbc2258007d3bc73cba96e381f410012a53d2654d2d1c9cdae7b642f'
    assert blob(receipt)=='561136199f31d7de69a081896fa62f66dc02eba0'
    assert blob(data)=='95819e30f876cc4fa3419a367ad89cb510d375f2' and sha(data)==digest
    assert {'native_result=success','run_id=47653602602','sha256='+digest}<=set(receipt.decode().splitlines())
    with zipfile.ZipFile(base/'evidence/run_47653602602.zip') as z:
        assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))==20
        names=json.loads(z.read('adapter/expected_names.json'))
        assert names==['neutralIV106W02QFX_'+k for k in
            ('rescale','parent_physical','contrast_physical','parent_link',
             'contrast_link','coarse','refined')]
        audit(z.read('adapter/axioms.log').decode(),names)
        assert blob(z.read('adapter/'+prefix+'FixedWitnessAdapter.lean'))=='94ad9b4b95674602c4b00d39724d5ea99d136d14'
    (evidence/'run_47653602602_status.txt').write_bytes(receipt)
    arith=research/'WeilDefect/Arithmetic'
    deps={'ScanTraversal':'74e46668792d0cd9074b7203061c0ebfffb56b62',
          'TwiddleRadius':'c092b686501047e4efb2bb3e323e35baac45111d',
          'TwiddleStage':'541c2055ab39ee518c50d1f1533162397cda01b1',
          'PhaseRoot':'62ec2287ca1dae1896490ab66bff57b20c6f9fe8',
          'FlatStage':'c7e7c3952c52f448cb53bad6fe64095efc371d36',
          'InputBridge':'07e63398c1566e107e56c6988fe5116a8172136e'}
    for k,v in deps.items():
        assert blob((arith/(prefix+k+'.lean')).read_bytes())==v,k
    inventory={}
    for name,pin in pins.items():
        b=(base/name).read_bytes()
        assert blob(b)==pin,name
        (evidence/name).write_bytes(b)
        if name.endswith('.lean'):
            assert not re.search(r'\b(sorry|admit|axiom|native_decide)\b',b.decode()),name
            dst=arith/name
            assert not dst.exists(),name
            dst.write_bytes(b)
            inventory[name]=re.findall(r'^#print axioms (\w+)\s*$',b.decode(),re.M)
            assert inventory[name]==re.findall(r'^theorem (\w+)\b',b.decode(),re.M)
    assert [len(inventory[prefix+k+'.lean']) for k in ('ProbeCore','ProbeFixture','ProbeEval','ProbeCheck')]==[10,0,8,9]
    # Parse the actual Lean literal; external generation is a static check only.
    raw=(base/(prefix+'ProbeFixture.lean')).read_text()
    claim=raw.split('def neutralIV106W02QFP_claim : QFPClaim :=',1)[1].split('def neutralIV106W02QFP_badOutput',1)[0].strip()
    rows,z,B,E=ast.literal_eval(claim)
    obj=json.loads(subprocess.check_output([sys.executable,str(base/'generate_fft_probe_fixture.py')]))
    assert json.loads(json.dumps(dict(rows=rows,checkpoint=z,B=B,E=E)))==obj
    assert [r[0] for r in rows]==list(range(64)) and z==rows[32][1]
    (evidence/'fixture.json').write_text(json.dumps(obj,indent=2)+'\n')
    # Confirm every transitive project import is among already authenticated
    # sources or the four new source pins, and preserve exact reachable pins.
    prior=json.loads((evidence.parent/'adapter/reachable_project_sources.json').read_text())
    fftzip=base/'evidence/run_47494991335.zip'
    with zipfile.ZipFile(fftzip) as zf:
        fft_pins=json.loads(zf.read('reachable_project_sources.json'))
        assert len(fft_pins)==46
        assert all(prior[k]==fft_pins[k] for k in prior.keys() & fft_pins.keys())
        prior.update(fft_pins)
    prior.update({'WeilDefect/Arithmetic/'+k:v for k,v in pins.items() if k.endswith('.lean')})
    closure={}
    for route in ('ProbeEval','ProbeCheck'):
        seen={}; pending=['WeilDefect/Arithmetic/'+prefix+route+'.lean']
        while pending:
            p=pending.pop()
            if p in seen: continue
            data=(research/p).read_bytes()
            assert p in prior and blob(data)==prior[p],p
            seen[p]=prior[p]
            pending.extend(i.replace('.','/')+'.lean' for i in re.findall(r'^\s*import\s+(WeilDefect\.[\w.]+)',data.decode(),re.M))
        closure[route]=seen
        names=inventory[prefix+'ProbeCore.lean']+inventory[prefix+route+'.lean']
        (evidence/(route+'_names.json')).write_text(json.dumps(names,indent=2)+'\n')
        (evidence/(route+'_audit.lean')).write_text('import WeilDefect.Arithmetic.'+prefix+route+'\n'+'\n'.join('#print axioms WeilDefect.'+n for n in names)+'\n')
    (evidence/'reachable_project_sources.json').write_text(json.dumps(closure,sort_keys=True,indent=2)+'\n')
    (evidence/'source_pins.json').write_text(json.dumps(pins,sort_keys=True,indent=2)+'\n')
    print('PASS_PROBE_STATIC_PINS_AND_SYNTHETIC_FIXTURE',len(rows),len(closure['ProbeEval']),len(closure['ProbeCheck']))
if __name__=='__main__':
    main()
