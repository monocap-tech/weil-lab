#!/usr/bin/env python3
"""Replay the Batch37 ledger mutation using authenticated parent and admission receipt.
This is a ledger-only check; native and independent evidence gates are separately recorded.
"""
import hashlib,json,sys
from pathlib import Path
from collections import Counter
def sha(x):return hashlib.sha256(x).hexdigest()
def need(ok,msg):
    if not ok:raise ValueError(msg)
def census(l):
    a=[s for s in l['slots'] if s['certified_group'] is not None]
    b=[s for s in l['slots'] if s['certified_group'] is None]
    need(len(l['slots'])==7835 and all(s['index']==i and type(s['rows']) is int and s['rows']>0 for i,s in enumerate(l['slots'])),'universe')
    c=Counter(s['certified_group'] for s in a);r=Counter()
    for s in a:r[s['certified_group']]+=s['rows']
    need(len(c)==len(l['groups'])==len({g['group'] for g in l['groups']}) and all((c[g['group']],r[g['group']])==(g['tables'],g['rows']) for g in l['groups']),'groups')
    v=[len(a),sum(s['rows'] for s in a),len(b),sum(s['rows'] for s in b)]
    need(v==[l[k] for k in ('certified_tables','certified_rows','residual_tables','residual_rows')],'census')
    return v
p=Path(__file__).resolve().parents[2]/'notes/provisional'
raw=(p/'NF618CertifiedSlotLedgerBatch36.json').read_bytes()
r=json.loads((p/'NF618W02Batch37Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='dac2e4f4c654fd703a336f9df23a9009578c24b176d1debfe42d11bcf88ebc7a','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='bf1753a5937a1548f4871406fe96893da5adecebcb38f367cdb5c0cf702d49f8' and r['independent']['sha256']=='85603ec5b312ed94c6888c1da72ace1e82d82c96616953c2ab1d2f2f96738a2a','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[7490,36220,345,1774],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==37 and s['certified_group'] is None] and len(ids)==len(set(ids))==116 and sum(l['slots'][i]['rows'] for i in ids)==591,'partition')
l['archives']['nf618-batch37-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch37-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch37',run=r['producer']['run'],tables=116,rows=591,audit_targets=1272,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch37'
l['certified_tables']+=116;l['certified_rows']+=591;l['residual_tables']-=116;l['residual_rows']-=591
need(census(l)==[7606,36811,229,1183],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='75418a0e3132106a30fb2495d7af57265ca365ddfa9b4737b02701a51b50bc3e' and out==(p/'NF618CertifiedSlotLedgerBatch37.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
