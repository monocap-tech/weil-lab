#!/usr/bin/env python3
"""Bounded partial evidence authentication; never admits rows."""
import argparse, hashlib, json, subprocess, sys
from pathlib import Path
import f41_r2 as r
PLAN_BLOB='3f694f299ad35b7d5f8d82113177f8045c85e474'
DRIVER_BLOB='18c68937d63b8c942d8a5205f13339e47f5bfbbb'
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--shard',type=int,required=True)
    p.add_argument('--out',type=Path,required=True)
    a=p.parse_args()
    r.require(__debug__ and 0<=a.shard<7,'invalid execution mode')
    here=Path(__file__).resolve().parent
    b=(here/'r3_candidates.json').read_bytes()
    r.require(r.blob(b)==PLAN_BLOB and r.blob((here/'f41_r2.py').read_bytes())==DRIVER_BLOB,'source mismatch')
    plan=json.loads(b)
    r.require(plan['schema']=='F41-R3-candidate-partition-v1' and plan['admission'] is False and plan['producer_run']==r.RUN and plan['producer_head']==r.HEAD,'plan identity')
    r.require([x['row'] for x in plan['rows']]==list(range(79,186)) and plan['recovery_rows']==list(range(186,242)),'partition')
    rows=plan['rows'][a.shard*16:(a.shard+1)*16]
    a.out.mkdir(parents=True,exist_ok=False)
    records=[]
    for x in rows:
        rr=str(x['row']).zfill(3)
        dest=a.out/(rr+'.json')
        cmd=[sys.executable,str(here/'f41_r2.py'),'--root','.','--row',str(x['row']),'--attempt',str(x['attempt']),'--job',str(x['job']),'--out',str(dest)]
        try:
            proc=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=600)
            # Never publish raw exception text containing signed download URLs.
            if proc.returncode!=0: raise RuntimeError('driver nonzero exit')
            raw=dest.read_bytes()
            receipt=json.loads(raw); binding=receipt['binding']
            r.require(receipt['schema']=='F41-partial-row-evidence-v1' and receipt['admission'] is False and receipt['legacy_custody'] is False,'receipt schema')
            r.require(all(binding[k]==x[k] for k in ('row','attempt','job')),'candidate binding')
            records.append(dict(**x,status='verified',receipt_sha256=hashlib.sha256(raw).hexdigest()))
        except Exception as e:
            dest.unlink(missing_ok=True)
            records.append(dict(**x,status='unverified',failure_class=type(e).__name__))
        print(rr,records[-1]['status'],flush=True)
    report=dict(schema='F41-R3-shard-report-v1',shard=a.shard,admission=False,records=records)
    (a.out/'report.json').write_text(json.dumps(report,sort_keys=True,indent=2)+'\n')
    # Report publication must precede workflow failure verdict.
if __name__=='__main__':main()
