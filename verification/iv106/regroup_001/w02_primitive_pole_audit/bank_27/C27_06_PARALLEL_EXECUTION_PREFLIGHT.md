# C27.06 parallel controller preflight

Status: REVIEW / implementation only. This is not authorization to dispatch
numerical work, upload research data, enable a paid service, or admit any
proposition.

## Frozen contract

- Controller source: `816d2766f20db5af08506755e528a90345d409d2`
- Numerical snapshot: `2ed470abe0a76ce081f6342409ce6b03d4a14bb4`
- Remaining range: `34 <= j < 4096`, for each of `coarse` and `refined`
- Geometry, arithmetic, receiver and verifier: unchanged from the pinned files
- New work: 8124 fibers in 16 independent ranges; `max-parallel: 8`
- Durable package target: at most 16 fibers and 128 MiB

`coupled_shell_parallel.py` creates a checkpoint manifest from exact verifier
outputs and includes all receipt, row-archive and verified files. A release asset
name binds the source commit, witness and half-open checkpoint range. Existing
assets are downloaded and verified for resume; upload never overwrites an asset.
The fan-in rejects gaps, overlaps, wrong witnesses, changed pins, malformed
intervals, missing raw custody and incorrect aggregate counts.

## Required preflight

1. Confirm the target branch head equals the reviewed controller predecessor and
   no Bank 27 shell writer is active or queued.
2. Confirm GitHub Actions public-run concurrency, account occupancy and the
   available runner timeout.
3. Create the proposed release only after the repository owner approves research
   dataset storage. Record repository, release tag, retention and platform terms.
4. Run the `preflight` workflow mode. It performs no numerical work or upload.
5. Run the `pilot` mode for `[34,50)` on each witness only after approval. Verify
   release upload, independent download, byte-for-byte SHA256 readback, canonical
   manifests and a restart with the same release without overwrite.
6. Exercise the fan-in in dry form on the pilot and confirm the two ranges remain
   incomplete. Authorization for `full` is separate and must follow pilot review.

## Explicit blockers

- Actual Actions concurrency and shared-account occupancy are unmeasured.
- Release storage allowance, total public-dataset policy compliance, immutable
  custody and retention are unmeasured.
- Approximate raw output is 8 GiB. Disk, transfer and remote-storage budgets must
  be approved before `full`.
- The controller cannot infer paid-runner or external-storage approval.
- A successful sampled finite shell does not discharge infinite alias tails,
  global pole/image addback, omitted Gamma tails, continuum sign, whole-bank
  PSD or proposition promotion.

## Failure and stop policy

Checkout, network and upload failures may be retried twice with bounded backoff.
An assertion, interval, count, pin, source-head or asset conflict is terminal for
that range and must not be retried as transport. Other independent shards may
finish, but terminal fan-in requires every range. No widening, witness
substitution, precision change, shared cursor update or proposition promotion is
permitted.
