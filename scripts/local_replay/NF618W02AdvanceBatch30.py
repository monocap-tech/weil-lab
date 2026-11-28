#!/usr/bin/env python3
"""Replay the Batch30 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch29.json').read_bytes()
r=json.loads((p/'NF618W02Batch30Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='776b8d296aba065ed877106aebfc2acc4432f01b2c5d2c7015ab45c567744f70','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='c8c4824fb13913cd6cd49061dcd4b63b1e16203f87296903146d5cdd8e2ee895' and r['independent']['sha256']=='a89a540733c43004224bbedbeb88fd6cf2960f59d675acffce100aa8c480e5ba','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[6673,32165,1162,5829],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==30 and s['certified_group'] is None] and len(ids)==len(set(ids))==112 and sum(l['slots'][i]['rows'] for i in ids)==610,'partition')
l['archives']['nf618-batch30-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch30-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch30',run=r['producer']['run'],tables=112,rows=610,audit_targets=1279,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch30'
l['certified_tables']+=112;l['certified_rows']+=610;l['residual_tables']-=112;l['residual_rows']-=610
need(census(l)==[6785,32775,1050,5219],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='d121132dfab214c311fc07c73c966449cc8e4d2426d429728479c0bc540f7363' and out==(p/'NF618CertifiedSlotLedgerBatch30.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
