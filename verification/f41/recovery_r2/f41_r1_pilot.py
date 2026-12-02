#!/usr/bin/env python3
"""Offline partial row185 evidence pilot; no admission, no Lean rebuild."""
import hashlib,json,re,sys,zipfile,io
from pathlib import Path
SHA='3346786e4e2170be48f2e31778066f4f5f8e26d751346d8270d7e6220e79bad9'
ROOT='WeilDefect/Generated/F41277/'
PREFIX='f41-277-'
NAMES=['f41277Row185'+x for x in ('Fast','ActualBank','PaymentTransport')]+['f41277Attach185'+x for x in ('HRowGate','HColGate','VGate','EH','EV','ActualPayment')]
PINS={'source_original_commit':'a431f903254000bb5ad8edbc276ccc8599da98f5','research_replay_commit':'3d3fa66956bef3a63f90ed9b5325141afaf43cb5','original_nf631_entries_archive_sha256':'e91a83cae117e98608aefa6849dac178e4ddb58dd1dffbfe37304ad248af9ed9','original_nf631_entries_gzip_sha256':'9e76e2dea4f46ed5fc3ff8875f804c186cd0cacb86c47295f0cd93d189b9f7e6','nf702_original_input_archive_sha256':'258637da71e96468ed7c6ac5b0a4480ce06cdee9989aef8e71a4cd09059789e0','nf702_original_payment_payload_sha256':'e6eac42fde8404c5198c78eebe56fdd3fb543549079695a641c9cc60acca9b03'}
SOURCES=dict(zip(('EnclosurePropagation','ExecutableEntryChecks','GramSchurAlgebra','IntegerCenters','ShardedEntryCustody','SolveResidual','TriangularEntryCustody'),('98c5e0498e916e2bcd0b372f73eaeb3b1435eba5ab93c95f79018d50d68d585f','b242dc674dbda0525c797e8ba1335197bcbe569e19cf1c5ed5505d12243d57eb','90132de4c7dd9bfb201ebc6db671f345f34c0c98fc406af3bc0674d8bc9c8602','1421fb8134eb195de9ddd8443961636da7f35cb7cb28ca7482da757694632161','53ba365e9b49748fee58ca4dc14ee9cd49c110a53fadd77aaf39cd23ec14a097','0269b5274aba72e7a8f4a2caf726fac912efc1481c14f6c31120207eabd0eb71','45169dea8d256690eeb1084a209df702a9628c1730de21106fc4149ee0909e98')))
SOURCES={'WeilDefect/Arithmetic/ActualZetaOriginalPhysical'+k+'.lean':v for k,v in SOURCES.items()}
def sha(b):return hashlib.sha256(b).hexdigest()
def check(b):
    with zipfile.ZipFile(io.BytesIO(b)) as z:
        names=z.namelist(); expected={ROOT+x for x in ['Row185.lean','Attach185.lean',PREFIX+'kernel-audit.json','manifest.json']}|{PREFIX+x for x in ['axioms.log','bank-build.log','full-attach.log','input-build.log','local-row.log','original-source.json']}
        assert len(names)==len(set(names))==10 and set(names)==expected and z.testzip() is None
        assert all(z.getinfo(n).file_size>0 for n in names)
        m=json.loads(z.read(ROOT+'manifest.json')); a=json.loads(z.read(ROOT+PREFIX+'kernel-audit.json')); o=json.loads(z.read(PREFIX+'original-source.json'))
        assert m['schema']==a['schema']=='F41-277-original-physical-row185-proposal-v1'
        assert m['row']==a['row']==185
        assert all(m[k]==a[k]==v for k,v in PINS.items())
        assert (m['H_lower_comparisons'],m['V_mixed_comparisons'],m['center_symmetry_comparisons'])==(186,4,242)
        assert m['original_bank']=='neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)' and m['original_payment']=='nf702OriginalInputs.payment'
        assert m['actual_payment_Lean_passed'] is False and a['actual_payment_Lean_passed'] is True and a['source_sha256_links_reverified'] is True
        assert all(m[k] is False and a[k] is False for k in ('full_F41_matrix_certified','F42_positive','RH_proved'))
        assert m['generated_files']==a['generated_files'] and set(m['generated_files'])=={'Row185.lean','Attach185.lean'}
        assert all(sha(z.read(ROOT+k))==v for k,v in m['generated_files'].items())
        assert o['historical_original_immutable_source_commit']==PINS['source_original_commit'] and o['source_anchor_checks']==42 and o['source_sha256']==SOURCES
        assert o['data_dependent_full_HV_entry_check_proved'] is False and o['physical_full_matrix_certified'] is False
        report={}
        for line in z.read(PREFIX+'axioms.log').decode().splitlines():
            match=re.fullmatch(r"'WeilDefect\.(\w+)' depends on axioms: \[([^\]]*)\]",line.strip())
            assert match and match[1] not in report
            s={x.strip() for x in match[2].split(',') if x.strip()};assert s<={'propext','Classical.choice','Quot.sound'};report[match[1]]=sorted(s)
        assert set(report)==set(NAMES) and m['axiom_names']==a['axiom_names']==NAMES and report==a['axiom_report']
        for n in ['local-row.log','full-attach.log','bank-build.log','input-build.log']:
            log=z.read(PREFIX+n).decode();assert log.strip() and not re.search(r'(^|\n).*?error:',log,re.I) and 'Build completed successfully' in log
        row=z.read(ROOT+'Row185.lean').decode();attach=z.read(ROOT+'Attach185.lean').decode()
        assert '(185:Fin 242)' in row and '(185:Fin 242)' in attach
        assert all(x in row for x in ('nf691OriginalLookup','neutralNF675OriginalRow_true_of_projection','decide +kernel','neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)',*NAMES[:3]))
        assert all(x in attach for x in ('import WeilDefect.Generated.NF702Inputs.Data','import WeilDefect.Generated.F41277.Row185','nf702OriginalInputs.payment','apply f41277Row185PaymentTransport',*NAMES[3:]))
    return {'row':185,'named_axioms':len(report),'source_pins':len(SOURCES),'generated_source_hashes':len(m['generated_files']),'archive_members':len(names),'admission':False}
def mutate(b,name,fn):
    out=io.BytesIO()
    with zipfile.ZipFile(io.BytesIO(b)) as z,zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as w:
        for n in z.namelist():
            data=z.read(n)
            if n==name:data=fn(data)
            if data is not None:w.writestr(n,data)
    return out.getvalue()
if __name__=='__main__':
    b=Path(sys.argv[1]).read_bytes();assert sha(b)==SHA
    result=check(b);neg=[(PREFIX+'axioms.log',lambda x:x.replace(b'propext',b'sorryAx')),(PREFIX+'axioms.log',lambda x:x+x.splitlines()[0]+b'\n'),(ROOT+'Row185.lean',lambda x:x+b'\n'),(ROOT+'Attach185.lean',lambda x:None),(PREFIX+'full-attach.log',lambda x:x+b'\nerror: injected\n'),(PREFIX+'original-source.json',lambda x:x.replace(b'98c5e049',b'00000000'))]
    for name,fn in neg:
        try:check(mutate(b,name,fn))
        except (AssertionError,KeyError,ValueError):continue
        raise AssertionError('mutation admitted: '+name)
    result.update({'negative_controls_refused':len(neg),'external_sha256':SHA});print(json.dumps(result,indent=2))
