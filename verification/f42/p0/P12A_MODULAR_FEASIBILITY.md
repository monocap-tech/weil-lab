# P12a — bounded modular pilot, 2026-12-04
Actual local Python/SymPy execution on NF706 Block001, original archive 14584532470 SHA pinned in script. 32 HD and 32 A coordinates, direct exact baseline PASS. Bound E = max row L1 mass * max absolute D entry + max absolute target. Pairwise coprimality explicitly verified by gcd against running product; product > E. All residue checks PASS.
family | modulus width | E bits | moduli | product bits | checks | direct seconds | setup seconds | residue seconds
HD | 31 | 12830 | 414 | 12834 | 13248 | .011242 | .011159 | 1.568846
HD | 61 | 12830 | 211 | 12871 | 6752 | .011242 | .029499 | .954499
HD | 127 | 12830 | 102 | 12954 | 3264 | .011242 | .041917 | .521941
A | 31 | 16943 | 547 | 16957 | 17504 | .012767 | .013811 | 2.857344
A | 61 | 16943 | 278 | 16958 | 8896 | .012767 | .035197 | 1.735691
A | 127 | 16943 | 134 | 17018 | 4288 | .012767 | .054797 | .991196
Two scalar negative controls per configuration: unit perturbation and perturbation divisible by first modulus but not second. Original executed script mislabeled these as 64 mutations; corrected output label in committed script, arithmetic unchanged. No coordinate mutation campaign or Lean verification claimed.
Decision: defer CRT architecture unless native benchmark demonstrates substantial benefit. Compare direct original products versus established NF706 prepack, on same tile and foundation; measure actual kernel time and RSS, including operand binding and source generation separately. No new mathematical admission.
