# FC-C0 — reverse criterion and owner census
2026-11-29. Parent charter commit d267327e3a3d5c955a5d60292baecc22585005c7.
Disposition: LOCALIZED-GAP (source-level dependency census; exact native receipt/consumer bindings remain open). No theorem admission or upstream cursor change.

## 1. Recovered actual terminal, not an inferred criterion
RETURN109-L at source revision 5a9e4d5752d7a16b60380d68a5901e7b3c01f719, file research/return109l/LogCarrierTerminalImplication.lean, blob 4f182f0b397a83d24e3a6106458eea1a39ea59e6, states:
- rh_of_nonneg (hnn : ∀ a : ℝ, ArithmeticNonneg a) : RiemannHypothesis
- global_nonneg_iff_rh : (∀ a : ℝ, ArithmeticNonneg a) ↔ RiemannHypothesis
- neutral_exclusion_iff_rh : NeutralExclusion ↔ RiemannHypothesis
- NeutralExclusion := ∀ c : ℝ, 0 < c → ∀ N : ℕ, Real.exp (2*c) < (N:ℝ) → ∀ x : V08I.logCarrier c, (1 + compactPart c N) x = 0 → x = 0.
Source explicitly says neither premise is established by this implication.

FirstCrossing source at same revision, research/return109l/LogCarrierFirstCrossing.lean blob c065884101964fa261e5cfbf7c481bf21f9fa6c0, defines ArithmeticNonneg a := ∀ g : NeutralLogHilbertCarrier a, 0 ≤ arithmeticForm a g. It states arithmeticNonneg_mono (a ≤ b) (ArithmeticNonneg b) : ArithmeticNonneg a, first_crossing_neutral_mode and nonneg_of_neutral_exclusion. A negative aperture implies a positive first-critical radius c with a nonzero signed kernel vector. Thus the source-level terminal is an OR of two equivalent sufficient hypotheses, NOT an AND of global sign and neutral exclusion.

Observed run 46238035332 success on exact revision; audit script research/return109l/audit_l.py blob e665848fbd8d1141d3f67c70de7f14bc9dfb20ff specifies 23 named audits and pinned suppliers. Actual receipt/log/archive not independently retrieved here. This is source-level theorem identification plus reported native success, not FINAL-COMP acceptance.

## 2. Reverse map and live ownership
| Leaf | Exact target or interface | Ownership / standing |
|---|---|---|
| FC-01/08 | RETURN109-L terminal above; compare with legacy F28 original criterion/transfer only as necessary | RETURN source recovered; receipt/admission pending |
| FC-02 | F08-077 full native nonnegativity ↔ literal neutralIV101Mixed real diagonal nonnegativity on supported complex Schwartz tests, for every a>0 | F08/IV103 source d0b44321f65381607593138187ee527ce7866058, verification/f08/f08_077/F08OriginalArithmeticTransfer.lean blob f711996d79a664eaa95e77e6af866bd807af8f55; dual native/archive acceptance reported #932 comment 7180424549, not re-audited here. Must compare RETURN arithmeticForm with this native form at exact shared physical input/normalization before consumption. |
| FC-03 | Complete original fixed-window sign incl. low/high, entire complement and effective Schur fill-in, not a restricted witness sign | IV #193. IV106 bank27 C27.05h report b510fbbb72538816abae27235d09135c20b67938 explicitly HOLDS complete response, continuum sign and whole-bank PSD. |
| FC-04 | F41 complete original 242×242 mixed physical matrix then F42 original signed form/domain attachment | Formalization #898/#861, with IV for F42. NF is evidence lineage, not separate certification authority. NF712 conditional triangular cache separate from accepted F40 968/968; exact dependency of each numerical branch on selected final route not yet proved. |
| FC-05 | RECON V10B99a.residual_certificate: exists a : Fin 16 → Fin 16 → ℂ, sum_i ‖V10B78a.correctedLoad i (a i)‖² ≤ 21/50000 | Source bf496873cf27248179b1d52567da64cd2a36239c, WeilDefect/MasterRecon/V10B99a.lean blob 1f46c783e31e571cfc7a8eca441ba8e15cc317c1. Explicitly no matrix sign or positivity. Exact consumer edge still unproved here; RETURN terminal audit pins older RECON suppliers, not V10B99 by identity. |
| FC-06 | ALP/CR exact signed-form transfer only if needed | Independent route, #935 explicit receiving gate; no adoption. RD002 #859 is separate arithmetic sufficient-condition route (energy hypothesis open). CP/PI optional, not required in absence of a proved edge. |
| FC-07 | Either cofinal full-aperture sign or every-positive-aperture signed-kernel exclusion, with actual source identity | IV owns original support extension; Formalization F25/F26/F27/F28 in #898; no all-aperture sign or neutral exclusion receipt located. RETURN supplies implication, not exclusion. |

Historical manifest source 614ba879f7389fdb620c474adaee273b00eac71c, research/obligations.json blob f19b0ba4f69c165b2916cbc3d96ee27dded5b652: W-ODD-NEG AND W-EVEN-FORM -> W-WHOLE-FORM -> W-GLOBAL-BRIDGE -> W-RH, plus LF-ORIGINAL-ATTACH. Preserve these IDs; #861/#898 supersede older certification ownership and counts. Parity decomposition is a possible route only with actual cross-term cancellation and domain coverage.

## 3. Structural discriminator for next Gate 0
By the recovered monotonicity direction, a cofinal positive-aperture family b_n -> +infinity with ArithmeticNonneg b_n for every n suffices for the universal RETURN premise: given any real a, choose n with a≤b_n. No uniform strictly positive margin in n is logically required for this implication. A finite list of apertures or restriction naturality alone is insufficient. This elementary conditional consequence is not a new Lean receipt or proof of any sign.

IV006 literal original mixed EF naturality is already present in exact source 614ba879f7389fdb620c474adaee273b00eac71c, WeilDefect/Arithmetic/ActualZetaPhaseIVWindowNaturality.lean blob 622b5442192fe0e79a3db437247fd8a2c5a6a838; #932 expressly warns not to repropose it. It preserves old-supported pairs, not signs of new directions.

Remaining interface: determine whether existing IV/ALP/RECON/NF outputs supply (A) a theorem with cofinal radius coverage, or (B) a universally quantified exclusion of the signed radical, possibly via an exact finite reduction that itself covers all radii. No finite certificate is automatically either. Do not duplicate IV or initiate a new investigation. The alternative may exploit first crossing and strict continuation, but no argument that excludes the first crossing is supplied here. No assertion that all other branches must finish for either route.

## 4. Terminal and next cursor
FC-C0 -> LOCALIZED-GAP. Criterion source-level identified. Critical unpaid proposition has exact quantifiers. Ownership of IV support extension retained; specific cross-branch consumer assignments and terminal receipts remain incomplete, not a fully validated DAG. Direct paths for generated RETURN closed-domain source returned 404; exact arithmeticForm definition and relation to F08 native operator must be recovered from the pinned assembly, not assumed. 
Next Gate 0: FC-G0-TERMINAL-INPUT-DICTIONARY. Project the narrow source/receiver comparison: exact arithmeticForm and F08 native diagonal, physical carrier/domain and normalization; verify named RETURN receipt and locate any existing cofinal-sign/neutral-exclusion supplier theorem. No new numerical banks, no upstream execution. If dictionary already exists, freeze exact pointer; otherwise localize the precise missing identity. Then route-select between cofinal positivity and neutral exclusion based on evidence, not assumed completion.

Native controls #193, #898, #861, #932, #935. Source observations are scoped and dated; provenance reviewed standing is stale. No new CI, proof status promotion, main merge or change of active research focus.
