#!/usr/bin/env python3
"""Replay the Batch36 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch35.json').read_bytes()
r=json.loads((p/'NF618W02Batch36Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='d76c8f50e1aa582d5bec7fd730cd5f426c8c536395841dd7810e01da21a094f0','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='4def2af6a6401f594d4fb4c0cfdd3f944709e3a6b4ed53cc95aadd78844d082a' and r['independent']['sha256']=='ff56cc60f11fb6eb253ff55af706ae1d29f24e82190cf4a272b30bfb2a28d87f','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[7374,35633,461,2361],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==36 and s['certified_group'] is None] and len(ids)==len(set(ids))==116 and sum(l['slots'][i]['rows'] for i in ids)==587,'partition')
l['archives']['nf618-batch36-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch36-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch36',run=r['producer']['run'],tables=116,rows=587,audit_targets=1280,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch36'
l['certified_tables']+=116;l['certified_rows']+=587;l['residual_tables']-=116;l['residual_rows']-=587
need(census(l)==[7490,36220,345,1774],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='dac2e4f4c654fd703a336f9df23a9009578c24b176d1debfe42d11bcf88ebc7a' and out==(p/'NF618CertifiedSlotLedgerBatch36.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
