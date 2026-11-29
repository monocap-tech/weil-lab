# V10B100 submission — matrix inequality and positivity at t = 1/4

Status: SUBMITTED, not yet compiled or admitted.

## Intended statements
- `V10B100a.archPole_nonneg`: for every `g : logCarrier (1/4)`, `0 ≤ re ⟨archPole g, g⟩`.
- `V10B100a.positivity_quarter`: the same for Archimedean + pole − prime.

## Route
`V10B18a.physical_matrix_certificate` with coercivity 1/8 on `retainedᗮ` (V10B92a),
`‖J‖ ≤ (log 2)^(-1/2)` and the trial section (V10B69a), corrected residual pairing
(V10B78a), residual total `≤ 21/50000` (V10B99a), pilot entries (V10B97a).
Matrix inequality: centre matrix `≥ I/100` (integer certificate V10B100c, generator
`verification/master_recon/v10b100_gen.py`), entry error costs `16·entryError`,
residual side costs `(8/log 2)·21/50000 ≈ 0.00485 < 0.01 − 16·entryError ≈ 0.00773`.

## Also compiled and audited
`V10B12a`, `V10B12b`, `V10B12c`, `V10B18a` (the receiving theorem and its supports).

## CI
Split jobs: shared modules, a preflight that elaborates V10B100a against `sorry`
stubs (not evidence), eight row jobs, then assembly and audit from the real modules.

## Scope
One window, t = 1/4. Nothing about other windows, neutral exclusion, support
exhaustion, global positivity or RH. Admission requires the full module build and
named axiom audit.
