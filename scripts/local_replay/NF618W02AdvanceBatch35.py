#!/usr/bin/env python3
"""Replay the Batch35 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch34.json').read_bytes()
r=json.loads((p/'NF618W02Batch35Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='5b2786d4e784e4085ac8fb235653dd223b302bcd52af2e0e2d679faed568eee6','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='a8a7981dbd27d6a6bc0a00802ba90620526e7b5cfd2b48107c8cb35261bdcd73' and r['independent']['sha256']=='113216aaf0fc09d343cf9003fbe146ba0db35239cc522af308fe2bfdf2e8c48c','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[7253,35061,582,2933],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==35 and s['certified_group'] is None] and len(ids)==len(set(ids))==121 and sum(l['slots'][i]['rows'] for i in ids)==572,'partition')
l['archives']['nf618-batch35-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch35-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch35',run=r['producer']['run'],tables=121,rows=572,audit_targets=1282,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch35'
l['certified_tables']+=121;l['certified_rows']+=572;l['residual_tables']-=121;l['residual_rows']-=572
need(census(l)==[7374,35633,461,2361],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='d76c8f50e1aa582d5bec7fd730cd5f426c8c536395841dd7810e01da21a094f0' and out==(p/'NF618CertifiedSlotLedgerBatch35.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
