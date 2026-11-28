#!/usr/bin/env python3
"""Replay the Batch28 ledger mutation using authenticated parent and admission receipt.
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
raw=(p/'NF618CertifiedSlotLedgerBatch27.json').read_bytes()
r=json.loads((p/'NF618W02Batch28Admission.json').read_bytes())
need(sha(raw)==r['parent']['sha256']=='10fd5f2826aec726e01e1b906dfad348050ab3ae1c87ff0ea80665135dcf695d','parent')
need(r['producer']['native_acceptance']==r['independent']['source_regeneration']==r['independent']['source_audit_gate']==r['admission']=='PASS','receipt')
need(r['producer']['sha256']=='71b9913167f9518588e5882bf86cdd6314108dfedbdb33c54e6f63fe7ef5f8cc' and r['independent']['sha256']=='649a518523afa23fc2cc6ee3a3904bebc650308787c285c85e0fff09297cd640','evidence pins')
need(r['checkpoint_gate']=='NOT_APPLICABLE_TO_NEW_SOURCE_REPLAY_CONTRACT' and r['universal_dispatch']=='HELD','scope')
l=json.loads(raw);need(census(l)==[6451,31021,1384,6973],'prior')
ids=r['slots'];need(ids==[s['index'] for s in l['slots'] if s['scheduled_batch']==28 and s['certified_group'] is None] and len(ids)==len(set(ids))==112 and sum(l['slots'][i]['rows'] for i in ids)==579,'partition')
l['archives']['nf618-batch28-native-source-evidence']=r['producer']['sha256']
l['archives']['nf618-batch28-independent-replay']=r['independent']['sha256']
l['groups'].append(dict(group='batch28',run=r['producer']['run'],tables=112,rows=579,audit_targets=1252,manifest_sha256=r['manifest_sha256'],evidence_sha256=r['producer']['sha256'],custody_contract='W02-source-replay-v1',independent_replay_sha256=r['independent']['sha256']))
for i in ids:l['slots'][i]['certified_group']='batch28'
l['certified_tables']+=112;l['certified_rows']+=579;l['residual_tables']-=112;l['residual_rows']-=579
need(census(l)==[6563,31600,1272,6394],'new census')
out=(json.dumps(l,indent=2)+'\n').encode()
need(sha(out)==r['result']['sha256']=='a962e28a736f3e6d23b95c467c768d252fd2deea9547dedf31e57ea2910bfc11' and out==(p/'NF618CertifiedSlotLedgerBatch28.json').read_bytes(),'ledger bytes')
print(json.dumps({'ledger_replay':'PASS','sha256':sha(out),'census':census(l)}))
