# IV106 Q01 — EC production staging resource reserve repair 02

Disposition: EC_PENDING_ASSEMBLY_RESERVE_REPAIR_STAGED; PASS_STATIC_PENDING_INVENTORY_64_OF_64; PASS_REMOTE_REVERSE_EQUALITY; PFA_REQUIRED; TAKEOFF_BLOCKED. No native execution, no new fixture generation, no production butterflies, no new admission.

Authority: Gate0 d9a5e87437050ebb0604f4ce28801162706141d0; PFA repair 01 blob 41f318a6ba84c14310b5fa06b91f11b847137705 at 0173bfb8a46a15d429597c71619bf1836c5e2ba8. Preserve all preceding scoped findings, including the limitations of the disposable helper reconstruction.

## Exact authorized repair

Runner original c6b6fe13361412d497a2253c8aa78fb884f23bf5; repaired blob cbb664a9086c77c3803217fec2213202d18389aa at candidate checkout 5ecaf2f5bac4796f3d30a436d0d9382d73292a64. Sole localized replacement in reserve():
- Compute pending_assembly as the count of assembly-class modules not in built.
- Compute assembly_reserve = 240 * pending_assembly.
- Replace fixed 4*240 with assembly_reserve in forecast.
- Record remaining_assembly_modules and assembly_reserve_seconds in routing before saving.

Remote fetch and reverse substitution recover the original runner text exactly. Preserve all other runner logic, category costs, multiplier 2, fixed 300 s reserve, 240 s assembly planning unit, per-target 120 s (+10 grace), near-cap 90 s, global internal deadline 6600 s, outer 120-minute job timeout, and evidence guard. The planning unit is not an independently established upper bound on actual assembly time, including grace or other overhead.

Dormant workflow repinned at bfd2c95e33ee0ffd1a0c88c19c62b5964ba777fd; blob 73941a5ae6293d9692369e5953de7befb03740f2. Exactly two candidate checkout substitutions and one runner blob substitution. Fetched remote workflow and reversed substitutions: exact original text recovered. No active workflow edit or dispatch.

## Independent static accounting discriminator

Reopened frozen manifest: 144 targets, 89 nonempty named-audit modules, 111 declarations. Independent JavaScript reproduction of runner classification over actual manifest yields 138 nonassembly modules and six assembly modules: ProductionCore, ProdRadii, ProdParentAssembly, ProdContrastAssembly, ProdTableAssembly, ProdControls. Exhaustively enumerated all 64 subsets of these six assembly modules as completed; pending count and 240 s component matched 6 minus completed count and 1440 minus 240 times completed count in all 64 cases.

Completed assemblies 0/1/2/3/4/5/6 give component reserves 1440/1200/960/720/480/240/0 s respectively. At initial post-pilot reserve, ProductionCore is complete and the other five are pending: 1200 s vs former 960 s, correction +240 s. This validates static inventory accounting only; did not execute the repaired Python runner or its actual routing/deadline code. No native measurement or resource-feasibility inference.

Verified remote unchanged pins:
- Manifest 2c1d651afb19d90d7b1a58d09ccdf2d9b26c9220
- Generator 4fc234c8f1aa9792fe3783b916b941ac536443f9
- Helper 1eae7c076e98a771d8243d37a56064d72c48a131
- ProductionCore 27bc7d8671a76d9155c1324b331349a33dcc4bb3
- ProbeCore 3b13bd59d3c90e5e2e48e7ff0ea0d59de2e4e241
- ScaleCore f6d0d9ba83b8a79c74529b48bef89f451a66c487

## NLA

PFA_Q01_FINITE_FFT_INSTANCE_CHECKER_PRODUCTION_STAGING_RESOURCE_RESERVE_REPAIR_02. Complete exact helper and runner syntax/authentication, controlled execution of reserve and routing with deterministic mocked costs/clock including deadline boundary, static import closure, negative-control contract strength, and workflow/custody budget review. Reconcile disposable generation with full authenticated helper before admission to TAKEOFF. No native activation until PFA accepts. Historical scoped admissions 168 unchanged; actual Lean elaboration, native resource feasibility and D_PLAN remain unverified. Production FFT, four terminal bounds, J/Jp, signed symbol, pole, Wave03, Bank27 and RH remain blocked. No mathematical or independent governance parameter changes in this repair.
