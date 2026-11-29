#!/usr/bin/env python3
"""Replay the Batch39 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch38.json').read_bytes()
r=json.loads((p/'NF618W02Batch39Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='90a8ebe9f92d5091a4ab5446b4acb79d66e6dde954ca92baebbfb0fefbef11e0','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='900e2797980701dcafc7b30db742345455e67c8fa342e1d72147e7431c094508' and r['independent']['sha256']=='c4657ebac34b76b4954cabfedd9acb1e30501505dda88885ef76cfbaa63b2bf9','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[7721,37407,114,587],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==39 and s['certified_group'] is None] and len(ids)==len(set(ids))==114 and sum(l['slots'][i]['rows'] for i in ids)==587,'partition')
need(ids==[s['index'] for s in l['slots'] if s['certified_group'] is None],'entire final residual partition')
l['archives']['nf618-batch39-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch39-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch39',run=r['producer']['run'],tables=114,rows=587,audit_targets=1274,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch39'
l['certified_tables']+=114;l['certified_rows']+=587;l['residual_tables']-=114;l['residual_rows']-=587
need(census(l)==[7835,37994,0,0],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='71e4794cc9c98f331bf7e05237d84f381666b7ac5e575fa1548181693f317f0c' and out==(p/'NF618CertifiedSlotLedgerBatch39.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
