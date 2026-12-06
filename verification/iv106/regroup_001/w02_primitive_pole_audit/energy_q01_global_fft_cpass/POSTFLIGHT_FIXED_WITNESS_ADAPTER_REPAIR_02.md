# IV106 Q01 fixed-witness adapter — Repair 02 POSTFLIGHT

Disposition: PASS_INDEPENDENT_ARCHIVE_AUTHENTICATION; PASS_EXACT_SOURCE_RECONCILIATION; PASS_STRICT_NAMED_AXIOMS_7_OF_7; ADMIT_SCOPED_FIXED_WITNESS_ADAPTER_7_OF_7. Cumulative scoped Q01 inventory 168 = 161 previously admitted FFT declarations + 7 adapter declarations, not a single fresh 168-name consolidated audit and not a count across other branches.

## Evidence
Run 47653602602, trigger cc1d0886e969f98f93ad2160c109e8b1e7caee58; native job 146094897882 SUCCESS; custody job 146103454752 SUCCESS; custody head 130b24418933a0bc1c8053f149ed77e49fa3ae64. Workflow blob af6f50693483320ef6f17b684dd27931809eeca0, candidate checkout 4def6174fcf985b4d69c41f8761e95e0b4b66186. Artifact 15990003537, preserved archive blob 95819e30f876cc4fa3419a367ad89cb510d375f2.

Independently decoded repository archive bytes, recomputed size 150445 and SHA256 dc75442ddbc2258007d3bc73cba96e381f410012a53d2654d2d1c9cdae7b642f matching artifact API and receipt. Independently decompressed all 20 members and verified uncompressed lengths and ZIP CRC32. Archived source exactly byte-matches both pinned candidate and custody-head source, Git blob 94ad9b4b95674602c4b00d39724d5ea99d136d14, SHA256 8f88f0c2bcbdf42c214d3c4a8c9ad780115dcfc77f2b667007836b31706ef463. Audit input SHA256 7860b11bd999e0f9f248a879084138b0038ce2561a06f1db4e6e57a628b40372; nonempty native .olean SHA256 ac294390a2c88f4ea8d63585207956d5454ee386f716662c15638b83af3b9c46; both match archived checksum inventory.

Archived source theorem list, expected_names.json, standalone audit input and standalone axioms.log match exactly in order, seven unique names and no additional log text; all seven use only propext, Classical.choice, Quot.sound. Native build and freshness check passed; Lean 4.34.0 (293d5d0c0c3f3dded4688b3ccd6a33939ac5102b). Archived bootstrap confirms predecessor audits 6/161/8, failed predecessor receipt authentication and 138 historical pins; archived preflight confirms 514 reachable project sources and seven targets. These predecessor checks were authenticated from the current native receipt, not independently replayed in this pass.

## Admitted exact statements
All names have prefix neutralIV106W02:
- QFX_rescale: m/2^87 = (2^987*m)/2^1074 exactly in the real field.
- QFX_parent_physical: complete zero-padded physical equality for length 665.
- QFX_contrast_physical: complete row-major physical equality for 665*32 = 21280, including zero padding.
- QFX_parent_link: combines exact physical equality and admitted existential receiver at N=8192.
- QFX_contrast_link: same at N=262144.
- QFX_coarse: attaches four parent links and one contrast link to the exact existing QAC coarse witness definitions.
- QFX_refined: analogous attachment to the existing refined witness definitions.

The source uses the actual QAC denominator 2^87, not 2^1074. No rounding; no replacement witness. The two positive-case proof repairs preserve the physical cast equality, and the negative branches retain the padding. The receiver remains existential in its terminal state and error radius. The adapter does not identify an external FFT output with that state. Gate 0's raw-byte digest reconciliation remains external evidence, not a generic Lean decoding theorem. No additional raw-input candidates admitted; Wave03 stays dormant. No production replay, no global FFT instance certification, no four terminal lower-bound hypotheses discharged, no Bank27 adoption or RH conclusion.

## Next relation position
NLA: CPASS_Q01_FIXED_WITNESS_FFT_OUTPUT_BINDING.
Recover the admitted QIR/QSC terminal state and radius contracts and the exact source of the actual execution receipts. Inventory available full stage/terminal traces versus digests and samples; identify the minimum sound instance checker or proof-producing replay which binds the actual FFT centers/radii to the fixed witness physical inputs. Do not infer equality from existential receiver, hash, or partial overlap samples. Preserve the alternative possibility of producing new certified enclosures for the same witnesses without claiming equality to historical outputs. No execution or dispatch from this postflight. Fourier J/Jp consumers, signed symbol including B12 remainder, pole correction, coverage and four terminal bounds remain downstream.

No Lean source or workflow changes. This report records the focused admission only.
