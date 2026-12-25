# IV106 Q01 — EC evidence guard repair 05

Disposition: EC_EVIDENCE_GUARD_REPAIR_STAGED; PASS_EXACT_LOCALIZED_RUNNER_DELTA; PFA_REQUIRED; TAKEOFF_BLOCKED; NATIVE_UNVERIFIED. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: POSTFLIGHT 02 at 896e43c78ab001d8210a9c66a76a241bbc679bc6. Run 51825346814 attempt 1 stopped L_RESOURCE at archive_guard after 26 clean targets; custody success. No new native execution or admission in this EC.

## Exact delta

Candidate checkout bf601fdf75dae28065d42f3f9d1ab24bdd4aa8f9. Runner old cbb664a9086c77c3803217fec2213202d18389aa -> df5bba998ad75a682893e50a247741ec0c58950d. Only two changes: zlib added to the import line, and archive_guard replaced. The new guard sums, over every file under the staging evidence folder, the deflate level 6 size (upload-artifact's default) plus a per-entry allowance, cached per path, size and mtime, and stops L_RESOURCE above 80 MiB of that estimate; it keeps a coarse uncompressed ceiling of 640 MiB; it records both numbers in routing.json (two new keys). Every built object is still retained in evidence. No change to ProductionCore, generator, helper, manifest, fixture, sources, target wall cap, memory guard, global clock, pilot order, near-cap rule, reserve forecast or custody job. The 90 MiB compressed custody cap in the workflow is unchanged and remains the outer limit.

## Dormant workflow

Exactly three substitutions: the candidate checkout ref, the candidate HEAD test, and the runner pin. Dormant blob 9e1d21bf1d2ade443b878ae5e3317ddd0b82a7b8 -> e15e9d2feb91ee0fe6fda39afac410f97fd57d4b. Core 1bd816c3, generator 78ed56dd, helper 1eae7c07, manifest f5312b7c, ProbeCore 3b13bd59 and ScaleCore f6d0d9ba pins unchanged. Active workflow remains the run 51825346814 blob 9e1d21bf; no dispatch.

## NLA

PFA_Q01_PRODUCTION_STAGING_EVIDENCE_GUARD_REPAIR_05: check the runner delta, test the new guard on the actual run 51825346814 evidence and at its 80 MiB boundary, rerun the PFA 03 verifier with the new runner, then one bounded takeoff. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
