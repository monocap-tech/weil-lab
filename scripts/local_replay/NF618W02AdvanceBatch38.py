#!/usr/bin/env python3
"""Replay the Batch38 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch37.json').read_bytes()
r=json.loads((p/'NF618W02Batch38Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='75418a0e3132106a30fb2495d7af57265ca365ddfa9b4737b02701a51b50bc3e','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='78ddc0c177f2de400ed09aa765878b9e96df1c3a0890211d44fdf61e4b3b29c5' and r['independent']['sha256']=='b2eef41e68d0839eb523e860f5e1b41faa1c650639a5376d960a53bc65352ea3','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[7606,36811,229,1183],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==38 and s['certified_group'] is None] and len(ids)==len(set(ids))==115 and sum(l['slots'][i]['rows'] for i in ids)==596,'partition')
l['archives']['nf618-batch38-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch38-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch38',run=r['producer']['run'],tables=115,rows=596,audit_targets=1288,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch38'
l['certified_tables']+=115;l['certified_rows']+=596;l['residual_tables']-=115;l['residual_rows']-=596
need(census(l)==[7721,37407,114,587],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='90a8ebe9f92d5091a4ab5446b4acb79d66e6dde954ca92baebbfb0fefbef11e0' and out==(p/'NF618CertifiedSlotLedgerBatch38.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
