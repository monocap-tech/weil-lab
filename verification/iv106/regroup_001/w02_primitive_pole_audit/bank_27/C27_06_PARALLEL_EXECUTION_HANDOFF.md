# C27.06 parallel shell execution — operator and agent handoff

Status: PROPOSED / implementation and preflight only. This document is not a dispatch authorization, theorem admission, or change to the frozen numerical carrier.

## Authority and operating roles

The GitHub Actions controller, not a language-model agent, owns the deterministic schedule, matrix fan-out, checks, retry limits, evidence transfer, fan-in and terminal receipt. A single supervising human or delegated coding agent may implement and inspect the controller, diagnose failed jobs, and propose bounded repairs. Copilot cloud agent is optional; never assign an agent to independently revise mathematics, approve its own proof, or decide that a failed inequality is admissible. No LLM call is necessary per fiber, checkpoint, shard, or successful run. Human intervention is required only for unapproved scope changes, permission/budget/storage exceptions, mathematical inconsistencies, or admission beyond this sampled shell.

## Frozen source and completed coverage

Repository: monocap-tech/weil-lab
Target branch: formalization/iv106-w02-primitive-pole-audit
Evidence snapshot: 2ed470abe0a76ce081f6342409ce6b03d4a14bb4
Bank: verification/iv106/regroup_001/w02_primitive_pole_audit/bank_27
Freeze: M=32, BP=487/200, theta=2/5, Q=8192, K=256, Kouter=2048, h=11/3325.
Coarse and refined are distinct witnesses at identical geometry, never substitutes for one another.
Core: 4097/4097 each, raw evidence complete.
Shell: 35/4097 each, j=0..33 and 4096 already admitted. For both witnesses remaining j in [34,4096); never redo admitted fibers by default.
Signed endpoint convention j=4096 maps to -4096; half-grid weights 1 at j=0,4096, 2 elsewhere, factor 3325/(8192*11).

Pinned blobs:
- finite_core_consolidation.json: 17d992136d049db8f72f81fc6124fb0c997ea1b2
- coarse_recovery_summary.json: 69b186abd2ac278cc3406485ff17bd406c248fc5
- core_vector_bulk_cursor.json: 132077f68927dbd995e842f69bc3a692cfa80e62
- refined_core_bulk_cursor.json: 514e46344190812b6575743935162c0fda506d86
- coupled_shell_pilot_summary.json: e4ac18125634e2906add4c104d34848aaa6258fc
- coupled_shell_rows.py: fba7fb7d82804d409defff5bec9d241b4f005527
- coupled_shell_pilot_verify.py: 4161b1c0426e57f1d416bbd88cb4b6149ae78312
- coupled_shell_bulk.py: 5bc4c9601ffce62d81fe968a711dab76093670a4
- shell_coarse_bulk_cursor.json: 8561e6e6ce341a0a82826a89f6c91c041d2edf23
- shell_refined_bulk_cursor.json: ea4c7eb7dbceb944871b12cfcb169edaa93b4460

Throughput run 46535815235: 64 new fibers, four durable checkpoints, 417 seconds wall time. 16-fiber processing 50.29–50.69 seconds excluding cache setup and Git transfers. Raw ZIP output about 1 MB/fiber. These observations are not guarantees of parallel throughput.

## Proposed partition and concurrency

16 independent shards (8 per witness), max-parallel 8 initially, fail-fast false. Use identical ranges for each witness:

| Shard | Half-open interval | Fibers |
|---|---|---:|
| 1 | [34,542) | 508 |
| 2 | [542,1050) | 508 |
| 3 | [1050,1558) | 508 |
| 4 | [1558,2066) | 508 |
| 5 | [2066,2574) | 508 |
| 6 | [2574,3082) | 508 |
| 7 | [3082,3589) | 507 |
| 8 | [3589,4096) | 507 |

Each shard owns its own output namespace. It must NOT write shared global cursors, mutate the target branch, or reuse the sequential driver's global-cursor requirement as its admission rule. Reuse the pinned core index and verified primitive/reduction routines; adapt only dispatch, independent local checkpoint bookkeeping, transport, and fan-in. Preserve 4-fiber numerical subranges and 16–32-fiber local checkpoints. Verify exactly 3584 shell aliases per fiber, all offbase D guards, cancellation identity intersections, 7168 transfer coordinate intersections, seven core aggregate intersections, and one positive outer denominator per fiber. Retain exact dyadic rows and outward rational sums. No floating-point heuristic decisions.

## Preflight and storage

1. Check live head, active jobs, account concurrency availability, public-data policy, permission scope, disk and transfer budget. GitHub Pro's documented standard runner concurrency is 40, but actual entitlement and shared account occupancy are not verified. Do not assume Copilot subscription or paid runner authorization.
2. Disable sequential shell auto-push trigger before parallel execution, with no active Bank27 writer. Keep earlier workflows on hold. Prevent overlapping controllers with one workflow-level concurrency group; do not place all matrix jobs in a common job-level group.
3. Use pinned checkout, Python/NumPy/platform assertions from successful wave, standard Linux runners, read-only source checkout at exact frozen commit, contents write only where required for durable evidence. Prefer narrow scopes and no long-lived credentials.
4. Test a small representative shard on each witness (new range, no double-admission) and demonstrate actual release asset upload, independent download and byte-for-byte SHA256 match, canonical manifests, restart without overwrite, and a successful fan-in dry run before full dispatch. Proposed release custody is not yet validated. Repository is public; do not upload private data or secrets. Confirm storage mechanism is suitable for a research dataset, account limits and platform terms. No charge-incurring compute/storage changes without approval.
5. Use release assets or approved durable external data storage for raw bytes; ordinary Git holds compact receipts, exact endpoints, source and archive hashes, stable locators, sizes, and admission records. Do not use expiring Actions artifacts as sole custody. Do not overwrite existing assets or delete historical evidence. If immutable release protection is available, seal after completion; otherwise explicitly record the weaker custody and require digest checks at retrieval. Cap each binary asset well below 2 GiB; target <=128 MiB per local checkpoint package, with deterministic unique names binding witness/range/source hash. Upload only once authenticated; verify downloaded bytes before recording durable completion. Keep all receipts and raw rows, not hashes alone.

## Controller, failure policy, and final admission

The controller runs a preflight job, a bounded matrix with max-parallel 8, then a single fan-in job. Each shard resumes from its own validated durable checkpoint manifest; verify adjacency, non-overlap, exact source/witness pins, counts, widths, and storage readback before skipping any range. Retry only transient checkout/network/upload errors at most twice with backoff; never retry a mathematical assertion failure as if it were transport. A failed verification emits the failing witness, j/k, interval/guard, inputs and source hashes and holds that range. Other independently scoped shards may finish; terminal fan-in requires all ranges. Stop on head drift, unexpected asset conflict, exhausted retries, disk/storage limits, permission failure, or invariant violation. No automatic widening, witness substitution, changing K, or weakening assertions.

The fan-in authenticates the four already admitted throughput summaries, the pilot, all new shard manifests and their underlying durable raw archives. Reject missing ranges, overlaps, duplicates, wrong witness, wrong signed base, nonpositive denominator, invalid interval, missing raw custody, changed pins, or inconsistent sums. Use exact Fraction aggregation with explicit outward rounding; reconstruct the weighted coupled-shell correction and outer margin per witness, retaining outer tau, complex C, D0, V0 and rank information for tail attachment. Expected new counts: 8124 fibers, 29,116,416 shell aliases, 58,232,832 transfer coordinate intersections, 56,868 core aggregate intersections, 8124 positive denominators. Final coverage: 4097 per witness, 8194 combined. Do not conflate sampled outer margin with complete continuum form.

Only the fan-in job may advance the canonical branch/cursor. Use a single atomic evidence commit, verify current head equals authorized predecessor, push without force, and authenticate remote readback. If head has moved, preserve shard evidence and HOLD for reconciliation. Emit machine-readable final report with ranges, archive locators/digests, failures, counts, elapsed time, and terminal status. A successful result may certify complete sampled finite shell only; infinite alias tail, global pole/image addback, omitted Gamma tail, continuum sign, fixed-witness positivity, whole-bank PSD and proposition promotion remain held.

## Agent assignment prompt

Implement the deterministic controller specified above on a dedicated implementation branch based on the frozen snapshot plus this handoff. Read and verify every pinned file. Produce a reviewable diff and a preflight plan, including storage/readback and resume tests. Do not dispatch full production, change frozen arithmetic, merge a PR, alter governance gates, enable paid services, or promote any proposition. Report explicit blockers and exact paths. Use the controller, not repeated AI requests, to execute the admitted numerical work. The repository owner or delegated authorized operator reviews the controller and authorizes the bounded pilot, then the full matrix after pilot evidence passes.

## References

- https://docs.github.com/en/actions/reference/limits
- https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/run-job-variations
- https://docs.github.com/en/actions/concepts/security/github_token
- https://docs.github.com/en/rest/releases/releases
- https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/risks-and-mitigations

