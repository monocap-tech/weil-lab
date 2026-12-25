# IV106 Q01 — EC contrastZero repair 06

Disposition: EC_CONTRAST_ZERO_REPAIR_STAGED; PASS_EXACT_LOCALIZED_GENERATOR_DELTA; PFA_REQUIRED; TAKEOFF_BLOCKED; NATIVE_UNVERIFIED. Written by an agent session (2026-12-25 UTC) on the owner's go-ahead for IV106 work.

Authority: POSTFLIGHT 03 at 10dc0401536243c54128fb5bdbedd097263e3c22. Run 51829329114 attempt 1 stopped at ProdContrastAssembly_build target wall cap after 79 clean targets; custody success. No new native execution or admission in this EC.

## Exact delta

Candidate checkout d0e8cad25527f7183291a24f0fdbe6f2e6cb504d. Generator 78ed56dd861fe8ba76a0b958876b01773f30cfe2 -> b584feb3e244ba9d688d9050214123868bbf92f4, one line: in contrastZero, `rw [E0C] at hf` followed by `refine ⟨f,hf,?_,?_⟩` becomes `refine ⟨f,hf.trans (by rw [E0C]),?_,?_⟩`. hf keeps the scan inside the run argument, so it matches the goal's left side syntactically; the tactic block rewrites only the result `some (f, scan …) = some (f, 1)`. The theorem statement, the other two bullets, parentZero (natively passed), ProductionCore, runner, manifest, fixture, data, tables, controls, caps, guards and schedule are unchanged. Inferred rather than measured: whether this removes the elaboration cost is a native obligation.

## Dormant workflow

Exactly three substitutions: candidate checkout ref, candidate HEAD test, generator pin. Dormant blob e15e9d2feb91ee0fe6fda39afac410f97fd57d4b -> 2552236dbbcca2a237cd255547fa71c870a7159f. Core 1bd816c3, runner df5bba99, helper 1eae7c07, manifest f5312b7c, ProbeCore 3b13bd59, ScaleCore f6d0d9ba unchanged. Active workflow remains e15e9d2f; no dispatch.

## NLA

PFA_Q01_PRODUCTION_STAGING_CONTRAST_ZERO_REPAIR_06, then one bounded takeoff. Historical scoped admissions 168 unchanged; four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked.
