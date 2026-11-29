#!/usr/bin/env python3
"""Replay the Batch34 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch33.json').read_bytes()
r=json.loads((p/'NF618W02Batch34Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='341a9453adf78b95ada00c5fc9a364feadc72e4a36b5f66e18e9e97ffc941d3c','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='451fa0f7db85ff910c64e970217817508f3182e2f5c26c844310c2c7bf6fa64f' and r['independent']['sha256']=='ae1213f511f0b40a28a9fd6c2d6067a98f0ffe3e3116ffa9fc538bab7732d613','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[7131,34487,704,3507],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==34 and s['certified_group'] is None] and len(ids)==len(set(ids))==122 and sum(l['slots'][i]['rows'] for i in ids)==574,'partition')
l['archives']['nf618-batch34-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch34-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch34',run=r['producer']['run'],tables=122,rows=574,audit_targets=1289,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch34'
l['certified_tables']+=122;l['certified_rows']+=574;l['residual_tables']-=122;l['residual_rows']-=574
need(census(l)==[7253,35061,582,2933],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='5b2786d4e784e4085ac8fb235653dd223b302bcd52af2e0e2d679faed568eee6' and out==(p/'NF618CertifiedSlotLedgerBatch34.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
