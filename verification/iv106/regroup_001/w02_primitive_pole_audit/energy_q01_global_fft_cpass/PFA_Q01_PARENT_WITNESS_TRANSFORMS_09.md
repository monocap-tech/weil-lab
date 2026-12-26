# IV106 Q01 — PFA seven parent-witness transforms 09

Disposition: PASS_STATIC_PFA_7_OF_7; TAKEOFF_ELIGIBLE_ON_OWNER_WORD; NATIVE_UNVERIFIED. Written by an agent session (2026-12-26 UTC).

Checks (pfa_parent_witness_09/pfa09_verify.py, receipt result.json), on the candidate 4d7cc28c92f424e5400a9332d08e4b653cd9c615:
- All 14 inputs hash to the dormant workflow's pins; every non-glob sparse path exists; py_compile PASS.
- For each witness the generator exits 0; the 252 expected modules exist with theorem lists exactly as the manifest; no forbidden tokens; imports closed under the manifest plus FixedWitnessAdapter and ScaleCore; the input module names the right QAC list; all 7 x 156 QPW names distinct.
- Independent data: each QAC list is re-parsed from the archive by following its own ++ definition; the quantization literals equal floor and radius of 10^40 m / 2^87; the 8192 permutation literals equal the bit-reversed padded centres.
- Independent stages: all 13 stages recomputed in the QGS_step form from those literals and the Z table, for each witness; every literal stage state, each assembly's B and R, and each chain's E1..E13 match (91 of 91 stages).
- Proof texts of the input checks and E0 are identical in form to the admitted staging proofs; parentZero uses the hf.trans form natively validated in staging run 51835126006.

Not checked: native elaboration and time; the matrix and seven-artifact custody job have never run.
