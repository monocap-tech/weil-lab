"""Nonpromoting F41 partial producer evidence recovery. Python 3, no Lean.

Run from a checkout of this branch:
  python verification/f41/completion_079_241/partial_custody.py selftest
  GH_TOKEN=... python verification/f41/completion_079_241/partial_custody.py pin --output pins.json
  GH_TOKEN=... python verification/f41/completion_079_241/partial_custody.py audit --row 79 --output row079.json

The existing complete-run pipeline and row auditors are unchanged.
A successful row publication is not a successful producer run. This adapter
invokes only the original verify_archive predicate, not its full-run wrapper.
No output is an accepted predecessor, complete-run receipt or aggregate trigger.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import zipfile
import pipeline as p

RUN = 45526535048
HEAD = '1efb451b3433548ec3c24bf09d5e11d9ed41ec24'
PLAN_BLOB = '6097804d8e3de6525eba9af6f22a333cca328d27'
SCHEMA = 'F41-partial-row-evidence-v1'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def paginated(path, key):
    out = []
    for page in range(1, 101):
        chunk = p.api(f'{path}?per_page=100&page={page}')
        out.extend(chunk[key])
        if len(chunk[key]) < 100:
            require(len(out) == chunk['total_count'], 'incomplete or changing pagination')
            return out
    raise ValueError('pagination limit')


def run_check(run):
    require(run['id'] == RUN and run['head_sha'] == HEAD
            and run['head_branch'] == 'main'
            and run['name'] == p.PRODUCER
            and run['path'].split('@')[0] == p.WORKFLOW
            and run['head_repository']['full_name'] == p.REPO
            and run['event'] in ('workflow_dispatch', 'push')
            and run['status'] == 'completed'
            and run['conclusion'] in ('success', 'failure'),
            'wrong or nonterminal producer')


def step(job, name):
    hits = [s for s in job.get('steps', []) if s['name'] == name]
    if len(hits) != 1:
        return None
    s = hits[0]
    if s['status'] != 'completed' or s['conclusion'] != 'success':
        return None
    if not s.get('started_at') or not s.get('completed_at'):
        return None
    if s['started_at'] > s['completed_at']:
        return None
    return s


def bind(row, art, jobs):
    rr = row['rr']
    require(art['name'] == row['artifact'] and not art['expired']
            and type(art['id']) is int and art['id'] > 0
            and art['size_in_bytes'] > 0
            and re.fullmatch(r'sha256:[0-9a-f]{64}', art['digest'])
            and art['workflow_run']['id'] == RUN
            and art['workflow_run']['head_sha'] == HEAD,
            'artifact identity mismatch')
    # Require a completed compile and publish step within the planned batch.
    # Job conclusion may be failure after a successfully published row.
    first = 79 + 8 * ((row['row'] - 79) // 8)
    last = min(first + 7, 241)
    candidates = []
    for job in jobs:
        if (job['run_id'] != RUN or job['head_sha'] != HEAD
                or job['name'] != f'Original rows {first:03d}-{last:03d}'):
            continue
        c = step(job, f'Compile and axiom-audit row {rr}')
        u = step(job, f'Publish row {rr} original kernel archive')
        if not c or not u or c['number'] >= u['number']:
            continue
        if not (c['completed_at'] <= u['started_at']
                <= art['created_at'] <= u['completed_at']):
            continue
        candidates.append((job, c, u))
    require(bool(candidates), 'no matching successful row publication')
    # Inherited successful jobs may appear again in later attempt listings.
    # A unique execution interval is required; retain all matching job IDs.
    intervals = {(c['started_at'], c['completed_at'], u['started_at'],
                  u['completed_at']) for j,c,u in candidates}
    require(len(intervals) == 1, 'ambiguous publication event')
    candidates.sort(key=lambda t: (t[0]['run_attempt'], t[0]['id']))
    job,c,u = candidates[0]
    return dict(row, artifact_id=art['id'], zip_sha256=art['digest'][7:],
                archive_bytes=art['size_in_bytes'], artifact_created_at=art['created_at'],
                run_id=RUN, head=HEAD, earliest_observed_attempt=job['run_attempt'],
                earliest_observed_job_id=job['id'],
                matching_jobs=[dict(id=j['id'], attempt=j['run_attempt'],
                                    status=j['status'], conclusion=j['conclusion'])
                               for j,_,_ in candidates],
                compile_step=c, publish_step=u)


def pin():
    require(p.digest_blob(p.PLAN) == PLAN_BLOB, 'plan blob mismatch')
    rows = p.load_plan()
    run = p.api(f'/actions/runs/{RUN}')
    run_check(run)
    artifacts = paginated(f'/actions/runs/{RUN}/artifacts', 'artifacts')
    jobs = []
    for attempt in range(1, run['run_attempt'] + 1):
        jobs.extend(paginated(f'/actions/runs/{RUN}/attempts/{attempt}/jobs', 'jobs'))
    byname = {r['artifact']: r for r in rows}
    require(len({a['name'] for a in artifacts}) == len(artifacts)
            and len({a['id'] for a in artifacts}) == len(artifacts),
            'duplicate artifact name or ID')
    pinned = []
    for a in artifacts:
        require(a['name'] in byname, 'unexpected artifact')
        pinned.append(bind(byname[a['name']], a, jobs))
    pinned.sort(key=lambda x: x['row'])
    # Refuse a concurrent rerun or mutable inventory during collection.
    again = p.api(f'/actions/runs/{RUN}')
    run_check(again)
    require(again['run_attempt'] == run['run_attempt']
            and again['updated_at'] == run['updated_at'], 'producer changed during pin')
    return dict(schema=SCHEMA, producer_run=RUN, producer_head=HEAD,
                producer_conclusion=run['conclusion'], latest_attempt=run['run_attempt'],
                rows=pinned, missing_rows=sorted(set(range(79,242)) -
                                                 {x['row'] for x in pinned}),
                accepted_frontier_changed=False, complete_run_receipt=False)


def audit(row_number):
    snapshot = pin()
    matches = [r for r in snapshot['rows'] if r['row'] == row_number]
    require(len(matches) == 1, 'row unavailable')
    x = matches[0]
    path = p.ROOT / x['auditor']
    require(p.digest_blob(path) == x['auditor_blob'], 'auditor blob mismatch')
    # The original auditor depends on assertions. Never permit -O.
    require(__debug__, 'Python optimization forbidden')
    spec = importlib.util.spec_from_file_location('f41_original_auditor', path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    require(module.ROW == row_number, 'auditor row mismatch')
    module.selftest()
    with tempfile.TemporaryDirectory() as tmp:
        archive = Path(tmp) / 'producer.zip'
        url = os.environ['GITHUB_API_URL'] + f'/repos/{p.REPO}/actions/artifacts/{x["artifact_id"]}/zip'
        subprocess.run(['curl', '-fsSL', '--retry', '3', '-H',
                        'Authorization: Bearer ' + os.environ['GH_TOKEN'],
                        url, '-o', str(archive)], check=True)
        data = archive.read_bytes()
        require(len(data) == x['archive_bytes']
                and hashlib.sha256(data).hexdigest() == x['zip_sha256'],
                'archive digest or size mismatch')
        with zipfile.ZipFile(archive) as z:
            checks = module.verify_archive(z)
    require(checks['row'] == row_number and checks['named_original_Lean_axiom_reports'] == 9
            and checks['only_standard_axioms_reported'] is True, 'row audit mismatch')
    # The original predicate includes hypothetical contiguous counts. Do not
    # export these as acceptance counts when recovering noncontiguous rows.
    for key in ('accepted_previous_original_full_payment_rows',
                'rows_covered_if_independently_verified',
                'remaining_original_full_payment_rows'):
        checks.pop(key, None)
    return dict(schema=SCHEMA, producer_conclusion=snapshot['producer_conclusion'],
                row_binding=x, original_archive_predicates=checks,
                partial_evidence_verified=True, accepted_frontier_changed=False,
                complete_run_receipt=False)


def selftest():
    row = dict(row=79, rr='079', artifact='test')
    art = dict(name='test', id=1, expired=False, size_in_bytes=1,
               digest='sha256:'+'a'*64, created_at='2026-11-25T02:14:12Z',
               workflow_run=dict(id=RUN, head_sha=HEAD))
    def s(name,n,start,end):
        return dict(name=name,number=n,status='completed',conclusion='success',
                    started_at=start,completed_at=end)
    c=s('Compile and axiom-audit row 079',17,'2026-11-25T02:00:00Z','2026-11-25T02:14:10Z')
    u=s('Publish row 079 original kernel archive',18,c['completed_at'],art['created_at'])
    j=dict(id=10,run_id=RUN,head_sha=HEAD,name='Original rows 079-086',
           run_attempt=1,status='completed',conclusion='failure',steps=[c,u])
    inherited=dict(j,id=20,run_attempt=2)
    good=bind(row,art,[inherited,j])
    require(good['earliest_observed_attempt']==1 and len(good['matching_jobs'])==2,'positive control')
    bad=[(dict(art,expired=True),[j]),(dict(art,digest='bad'),[j]),
         (dict(art,created_at='2026-11-25T02:15:00Z'),[j]),
         (art,[dict(j,head_sha='bad')]),(art,[dict(j,steps=[c,dict(u,conclusion='failure')])]),
         (art,[dict(j,name='Original rows 087-094')]),
         (art,[j,dict(inherited,steps=[dict(c,started_at='2026-11-25T02:01:00Z'),u])])]
    for a,js in bad:
        try:
            bind(row,a,js)
        except ValueError:
            continue
        raise AssertionError('negative control accepted')
    print('partial metadata positive control and 7 refusal controls PASS; no Lean')


def main():
    require(__debug__, 'Python optimization forbidden')
    ap=argparse.ArgumentParser()
    sub=ap.add_subparsers(dest='mode',required=True)
    sub.add_parser('selftest')
    for name in ('pin','audit'):
        q=sub.add_parser(name)
        q.add_argument('--output',type=Path,required=True)
        if name=='audit':
            q.add_argument('--row',type=int,required=True)
    a=ap.parse_args()
    if a.mode=='selftest':
        selftest()
        return
    os.environ.setdefault('GITHUB_API_URL','https://api.github.com')
    result=pin() if a.mode=='pin' else audit(a.row)
    with a.output.open('x') as f:
        json.dump(result,f,indent=2,sort_keys=True)
        f.write('\n')


if __name__=='__main__':
    main()
