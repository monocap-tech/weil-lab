# V10B96 revision 1 (not a compile repair)

Run 46288368738 (job 141426074182, head f49ed29) succeeded: 34/34 audit. Not admitted: generating the real data showed that the check `|g| <= L D^2` in `closeOK` cannot hold (the normalized Gram value over z in [0,1] reaches 1.15). The theorem was true but unusable. Changed to `|g| <= 2 L D^2`; the Archimedean-constant error term in `entryError` becomes (1/8192 + 1/50000) instead of half of it. The revised bank needs its own run.
