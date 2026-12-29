# FC-07 — Right continuation custody checkpoint
Date: 2026-12-29 | Status: PAPER_ONLY / RECOVERED_SUMMARY / NONPROMOTING

## Scope and provenance
Companion to *Weil investigation handoff (Dec 29, 2026)*, §§5–8; control issue weil-lab #193. Recovered from prior ChatGPT paper-investigation summaries. Full historical derivations have **not** been recovered; this record is not a proof receipt. The source checkpoint was locally hashed as SHA-256 `f2a9753e9817e3f1b299e9d004b76b5e6fdba14745ee95e798b771a16bcd8adc`.

## Recovered inventory
- Quantitative V08K bound and p=4/CRT-01 connection reported in handoff; exact constants, proof and attachment not recovered. p=4 is not established FC-07-equivalent.
- Local right continuation and relative margin control: conditional. Finite-aperture nonaccumulation remains open.
- Interior arithmetic commutator [∂x,A_c]=0 distributionally: reported paper derivation; zero extension produces endpoint Dirac residuals. Native hypotheses and formulas require recovery.
- Exterior residual support and exponential-moment representation: reported paper derivation. Far-exterior vanishing on an open interval reportedly forces M(-1/2)=M(2j+1/2)=0 for all j≥0, hence f=0 under the uniqueness lemma's hypotheses. Exact moment definition, domain, convergence and uniqueness proof not recovered.
- **Interior-to-exterior residual transmission: OPEN.** Interior radical equation has not been shown to imply exterior vanishing required by the uniqueness argument.

## Independently stated abstract conditional lemma
For a norm-differentiable self-adjoint family G_a=I+D_a on a fixed Hilbert space, if G'_a ≥ -F(a)G_a with F locally integrable, integration of scalar quadratic forms gives G_b ≥ exp(-∫_a^b F)G_a. This prevents finite-aperture margin collapse from a strictly positive seed provided the bound holds throughout the interval. Native applicability is unproved. If ||D_a-D_{a,N}||≤ε and P_N contains the range of D_{a,N}, a unit eigenvector at δ<1 satisfies ||(I-P_N)u||≤ε/(1-δ). This is localization, not derivative sign control.

## Restart contract
Recover exact exterior uniqueness hypotheses and native operator definitions; derive or refute transmission from the interior radical equation. Check endpoint distributions, exterior support, moment convergence and any implicit RH assumptions. Stop at first missing implication. Do not infer L1 or FC-07 from interior cancellation alone. No CI, retired lane reopening or FINAL-COMP modification. No Lean or native audit claimed.

## Parallel-agent handoff
This paper cursor supplements, but neither supersedes nor discharges, the #193 S1–S4 / uniform principle U certificate work. The other agent should read the complete derivations before assuming any derived status. Maintain independent custody and compare only source-faithful statements.

## GitHub custody
Source checkpoint: `FC07_right_continuation_checkpoint_2026-12-29.md` (local), SHA-256 listed above; reflowed here for repository custody. Destination: `research/fc07-right-continuation`, `handoffs/agent/2026-12-29-chatgpt-fc07-right-continuation.md`. Do not merge or promote without owner decision.
