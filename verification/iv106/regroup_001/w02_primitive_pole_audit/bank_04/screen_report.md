# IV106 W02 — Bank04 cardinal geometry A-pass
Parent Bank03 d747b1c2c3449b12edde351cd1e2251a9b303a17.
Script cardinal_cosine_screen.py; locally executed NumPy/SciPy.
Gate: fixed h=11/3325, N=665, symbol, signed poles, reciprocal weight, literal indicator correction lattice. Trial phi(u)=1+t cos(2*pi*u), |u|<=1/2, t in [-1,1]. Exact cardinal normalization; coefficient unit vector has physical squared norm 1+t^2/2 in normalized cell coordinates. No alteration of complementary kernel. A-only.
Minimal evidence: optimistic residual Gram (unrestricted complex lattice correction) upper envelope on attainable finite-band margin. Stop on negative witness for entire family, otherwise finite exterior screen. Compare coarse and refined inherited grids for quadrature sensitivity (not certified). Do not formalize a failed candidate.
Commands: OPENBLAS_NUM_THREADS=2 python cardinal_cosine_screen.py; OPENBLAS_NUM_THREADS=2 python -c 'from cardinal_cosine_screen import screen; screen(16384,64,[-1,0,1])'.
Local script Git blob SHA 8dadea393e293d56dbd03ca9b873ea6505abc40a.

## Raw stdout
```jsonl
{"Q": 8192, "K": 32, "t": -1, "min_opt": [-14.243966804652592, -13.795627123675663, -13.031559232584092], "physical_min": -9.495977869768394, "witness_E": 3.637629230724079, "witness_Ropt": 17.881596035376678, "direct_margin": -14.2439668046526, "peak": 3}
{"Q": 8192, "K": 32, "t": -0.5, "min_opt": [-3.5403291668736654, -3.411507447882786, -2.993411374826229], "physical_min": -3.1469592594432583, "witness_E": 0.9098334212065776, "witness_Ropt": 4.450162588080244, "direct_margin": -3.5403291668736663, "peak": 3}
{"Q": 8192, "K": 32, "t": 0, "min_opt": [-1.071585207191477, -1.0093354445427738, -0.43020167740282417], "physical_min": -1.071585207191477, "witness_E": 4.374300346254807, "witness_Ropt": 5.445885553446284, "direct_margin": -1.071585207191477, "peak": 314}
{"Q": 8192, "K": 32, "t": 0.5, "min_opt": [-3.535631960718551, -3.4179123039658976, -3.008673369452594], "physical_min": -3.142783965083156, "witness_E": 0.9083943812566511, "witness_Ropt": 4.444026341975203, "direct_margin": -3.535631960718552, "peak": 3}
{"Q": 8192, "K": 32, "t": 1, "min_opt": [-14.230581144135005, -13.81469040257702, -12.998599643249902], "physical_min": -9.487054096090004, "witness_E": 3.6300431900069454, "witness_Ropt": 17.860624334141953, "direct_margin": -14.230581144135007, "peak": 3}
{"Q": 8192, "K": 32, "baseline_witness_quadratic": [-1.0715852071914769, -0.034602564808792646, -6.799483943627637]}
{"Q": 16384, "K": 64, "t": -1, "min_opt": [-14.244004216078235, -13.795708553493549, -13.031655762841703], "physical_min": -9.496002810718823, "witness_E": 3.6376969009500026, "witness_Ropt": 17.881701117028232, "direct_margin": -14.24400421607823, "peak": 3}
{"Q": 16384, "K": 64, "t": 0, "min_opt": [-1.0638349221323917, -1.001411883336643, -0.42906743215133636], "physical_min": -1.0638349221323917, "witness_E": 4.402991568029921, "witness_Ropt": 5.466826490162314, "direct_margin": -1.0638349221323926, "peak": 314}
{"Q": 16384, "K": 64, "t": 1, "min_opt": [-14.230596968885896, -13.81471124826079, -12.998615302059672], "physical_min": -9.487064645923931, "witness_E": 3.6300461765422596, "witness_Ropt": 17.86064314542816, "direct_margin": -14.2305969688859, "peak": 3}
{"Q": 16384, "K": 64, "baseline_witness_quadratic": [-1.0638349221323922, -0.02664213100278623, -6.830005115473442]}
```

## Disposition
The optimistic residual projection is fixed, hence on a fixed coefficient direction the sampled margin is exactly quadratic in t (in exact arithmetic on the sampled grid). The baseline eigenvector yields a negative quadratic with nominal global maximum -1.0715411840898241 (coarse, t=-0.0025444993396316197), -1.0638089410704321 (refined, t=-0.0019503741616846103). This excludes the entire common cosine-profile line operationally, not just the five probes, at numerical status only. Large changes also create a low-frequency negative witness. The unrestricted complex-lattice correction relaxes finite real exterior correction, so no finite exterior evaluation required for rejection on these sampled grids.
SCREEN_NEGATIVE_COMMON_COSINE_FAMILY
HOLD_NUMERICAL_CERTIFICATION
HOLD_WEIGHTED_RECEIVER
NO_PROPOSITION_PROMOTION
No directed rounding, quadrature/tail enclosures, Lean execution, analytic admission, archive authentication, or exact Schur negativity. Next: discriminate richer zero-cell-mass correctors with coefficient-dependent geometry (joint trial-space optimization rather than another one-parameter sweep), versus sharper complementary inverse reserve. Do not infer all cardinal geometry inadequate.
