#!/usr/bin/env python3
"""Replay the Batch31 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch30.json').read_bytes()
r=json.loads((p/'NF618W02Batch31Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='d121132dfab214c311fc07c73c966449cc8e4d2426d429728479c0bc540f7363','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='44afcc41100f0afd77a7166e5a3758d1da32ef9f48d9d7614fa68ccd2d281b6e' and r['independent']['sha256']=='64e078d31d43740b1f5eb016422a96c486c2eca80070362901b49565d48a10b3','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[6785,32775,1050,5219],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==31 and s['certified_group'] is None] and len(ids)==len(set(ids))==117 and sum(l['slots'][i]['rows'] for i in ids)==604,'partition')
l['archives']['nf618-batch31-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch31-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch31',run=r['producer']['run'],tables=117,rows=604,audit_targets=1302,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch31'
l['certified_tables']+=117;l['certified_rows']+=604;l['residual_tables']-=117;l['residual_rows']-=604
need(census(l)==[6902,33379,933,4615],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='eef10cd25780f9ab0e5fa63474d1a85d8f20c2e64d66e73cda74a5dc9b0b67a1' and out==(p/'NF618CertifiedSlotLedgerBatch31.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
