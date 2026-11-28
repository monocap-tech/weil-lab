#!/usr/bin/env python3
"""Replay the Batch27 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch26.json').read_bytes()
r=json.loads((p/'NF618W02Batch27Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='52c53dae7339950755b094be4534f8d27e83ac6e80b79472dc53e9e994e01dee','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='4f799b58fe1d84831259bab304967ea8827e948520cd5d8176588b1261a6303f' and r['independent']['sha256']=='01623b178dc00f0fe3f98b18a089c26f495276c93efc2b4e409efe658f6072a8','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[6337,30427,1498,7567],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==27 and s['certified_group'] is None] and len(ids)==len(set(ids))==114 and sum(l['slots'][i]['rows'] for i in ids)==594,'partition')
l['archives']['nf618-batch27-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch27-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch27',run=r['producer']['run'],tables=114,rows=594,audit_targets=1270,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch27'
l['certified_tables']+=114;l['certified_rows']+=594;l['residual_tables']-=114;l['residual_rows']-=594
need(census(l)==[6451,31021,1384,6973],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='10fd5f2826aec726e01e1b906dfad348050ab3ae1c87ff0ea80665135dcf695d' and out==(p/'NF618CertifiedSlotLedgerBatch27.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
