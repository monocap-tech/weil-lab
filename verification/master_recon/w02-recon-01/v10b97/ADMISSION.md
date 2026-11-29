# V10B97 admission — the 16x16 pilot entries

Source 078b225b59abd083dd0aeeb1a3de1f96a7b1109d, activation f297142e4dfe28248bf8158310857d013c99a2ec, V10B97a blob 677c11c8a0735fb66347f86e3ffc4fa87d6e0134, run 46291227902 job 141435061206 completed success on the first attempt. 516/516 declarations audited from the build log (named-audit.json); only propext, Classical.choice, Quot.sound; no sorryAx.

Admit WeilDefect.MasterRecon.V10B97a (19 theorems: certify, table_facts, row_bound00..15, pilot_entries). W02 +406 (=387+19). The 497 generated kernel checks (V10B97t, c00..c15, r00..r15) are audited supporting declarations, recorded and not added to the count.

Result (pilot_entries): for all i, j, <archPole v_i, v_j> is within 1/2^24 + (1/8192 + 1/50000) + 1/2^30 (about 1.4e-4) of the rational centre(i,j)/2^40.

Scope: matrix entries only. Exact arithmetic outside Lean gives smallest LDL pivot 0.0423 for centres - I/100; that is not certified. No residual, matrix inequality or positivity claim. Suspensions and holds unchanged. Phase IV adoption 0. Self-reviewed only.
