# Bank 27 — coarse terminal hold / refined readiness audit

Parent hold: 5646abd1ba059fdb13794f58736b0394eaf0f3cd.
Coarse terminal: 88281eaa96049bbc880d5560fe89bb619a1fff19; run 46409847508 success.
Cursor: PASS_COMPLETE_COARSE, 4097/4097, next_coarse_j=4096, remaining_coarse=0, remaining_refined=4097. Terminal summary SHA256 029a34b479dfc6f6d332e49be7e5ed9a06f95fc1b6dfe7e063bb13fdc5e44372.
Automatic coarse push trigger removed, workflow blob 882b64df2db4146948432ddafa8b3f8ebcb9f84c; manual dispatch retained. No active coarse run observed.

## Refined source readiness
Frozen M32, BP=487/200, theta=2/5, Q=8192, K=256, Kouter=2048, h=11/3325 unchanged. Refined refers to the second exact witness, not a change in Q or K.
- Refined M32 carrier blob 0f03d1d21a2def4c987c981a27f479876015bc40 and original witness blob effe9a7df9ea4ba09226494231a8a0dfc29b2227 both retrievable; runtime raw SHA256 checks remain mandatory under dyadic.py.
- Reopened fft_refined.jsonl ac6b6e8f14146304380b74c1b789c545e887308b, fft_refined_clip.jsonl 279a0166e9ba2efac0b5a270259268e713963156, clip_refined_0/4/8/12.jsonl (4de6129704c1aebe9b329d87e694f06fbe4f4f13, 9c7e60c2b100191420a33e36a7c700db7819dac4, c4ba53e495cf88fb0771ca60ecd49deef1e87379, 688227bb45eeadf3457d2e3e4110c846c6aedee5).
- Receipt coverage checked against refined clipping.jsonl: 15 distinct cases (0 and 14 signed clips), 45 component transforms, all with 64-hex centre digests and 18 stage radii. Clip cases: 0,-21254,-6705,14576,-10627,10654,-13410,7871,-15568,5713,-18823,2458,-20114,1167,27.
- Refined moment receipts, phase and resonance records already exist. Reopened moments_report.md, phase_report.md, resonance_report.md, symbol_uniform_report.md. Resonant Fourier components are not completed core fibers.
- Existing core_vector_repin.py and actions_repin_continue.py are explicitly coarse-specific; coarse packed-array and moment pins cannot be reused as refined inputs. No installed refined bulk receiver or durable refined cache identified in inspected Bank27 directory/workflow inventory.

## Next bounded operation
Compile a distinct refined cache regeneration/custody adapter from pinned directed_fft.py and the refined receipts. Restore exact refined carrier paths using Git blobs, verify raw identities, regenerate 45 transforms checking centre digest, stage radii, final radius and max centre L1, verify lossless packing, persist per-case archives and seal a new refined manifest. Use isolated refined paths; do not overwrite coarse custody. A one-case execution pilot is the first separation gate before full cache regeneration. Then compile and authenticate a refined-specific finite core receiver and independent verifier, explicitly covering j=0 and signed Nyquist before bulk interior traversal. Reuse arithmetic only where witness-independent; refined clipping, moments, pole and comparison data must be repinned.

Readiness is a source/access audit only. No refined FFT regeneration or core execution in this pass; no new certified fibers. Hold shell, infinite tail, continuum sign, whole-bank PSD, proposition promotion.

Terminal: PASS_COARSE_HOLD_REFINED_SOURCE_READY; HOLD_REFINED_CACHE_REGENERATION_AND_RECEIVER_INSTALLATION.

R1 provenance correction: the earlier inline clip_refined_4 pin duplicated clip_refined_12. The exact live source was reopened; corrected above. No case coverage or mathematical claim changes.
