# IV106 Q01 — EC seven parent-witness transforms 09

Disposition: EC_SEVEN_PARENT_WITNESS_TRANSFORMS_STAGED; PFA_PASSED_STATIC; DORMANT; TAKEOFF_HELD_FOR_OWNER. Written by an agent session (2026-12-26 UTC). Owner asked to prepare these with no CI until he says (2026-12-26 03:29:06 UTC, "Admit and prepare seven").

Authority: ADMISSION_Q01_PARENT_TRANSFORM_PILOT.md; POSTFLIGHT_Q01_PARENT_TRANSFORM_PILOT_02.md. Candidate 4d7cc28c92f424e5400a9332d08e4b653cd9c615.

## Scope

The seven parent witnesses besides coarse A, each M=665, L=13, N=8192: coarse B, C, D and refined A, B, C, D (QAC data from the same authenticated witness archive run_46829777028.zip, WitnessMass SHA256 a7210597…f129). For each, one job proves the same route as the admitted pilot:

- WxxInput: neutralIV106W02QPW_<w>_n := QFX_parent QAC_<w>data;
- six quantization checks and eight permutation checks (the staging D_INIT pattern, same proofs);
- exact E0 = 1 through scanOne at index 0;
- WxxParentAssembly: parentIds, parentOut, parentSlots, parentFamily, parentAll, and parentZero in the fast form validated by contrastZero;
- 13 stages of 4 chunks of 1024 pairs, 13 stage assemblies, and WxxChain with run00..run13 and controls wrongRadius, wrongOutput.

Headline per witness: neutralIV106W02QPW_<w>_run13 : ∃ f, QSC_run 13 665 … 13 = some (f, E13) ∧ f agrees with the literal terminal state on 0..8191. Terminal radii E13 (untrusted, to be kernel-checked): cB 72110, cC 33102, cD 5019142, rA 119763374, rB 72110, rC 33037, rD 5019150.

## Sources (pinned)

generate_fft_parent_witness.py 23cebb8e; run_fft_parent_witness.py 1d301e35 (pilot runner with the witness tag, its manifest section, the witness generator, its chunk and check class names and hash-only custody for its 104 stage blocks); FFT_PARENT_WITNESS_EXPECTED_NAMES.json 545a2f1f (7 sections of 252 modules, 101 audit modules, 156 names each; ProductionCore, PilotCore and ScalePrefix4096 identical to the admitted pilot's). PilotCore, ProductionCore, ScaleCore and the table generator are the admitted ones.

## Dormant workflow

FFT_PARENT_WITNESS_WORKFLOW_DORMANT.yml (cb69ce33): the pilot workflow with a seven-way matrix (fail-fast off), one artifact per witness, and a custody job that saves all seven archives (each under the 90 MiB cap) in one commit and reads every digest back. Trigger path .github/workflows/iv106-w02-energy-q01-fft-parent-witnesses.yml, which does not exist: nothing runs until the owner says. If any witness job ends without its artifact, custody fails closed and saves none; that is a known limit.

## Cost (projection from the pilot)

Seven jobs in parallel, each about 105 minutes (33 bootstrap, about 70 checking): about 12 runner-hours; about 105 MB of evidence added to the repository in one commit.

## NLA

On the owner's word only: TAKEOFF by copying the dormant workflow to the trigger path. Contrast transforms and the full campaign remain on hold.
