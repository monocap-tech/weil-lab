#!/usr/bin/env python3
"""CI preflight only. Overwrites V10B97a and V10B99a in a throwaway checkout with
`sorry` stubs so that elaboration errors in V10B100a surface before the long row
builds. Nothing produced from these stubs is evidence of anything."""
import re
from pathlib import Path
root = Path("WeilDefect/MasterRecon")
rows = []
for i in range(16):
    s = (root / f"V10B97r{i:02d}.lean").read_text()
    rows.append(re.search(r"^def a : List ℤ := (\[[^\]]*\])", s, re.M).group(1))
(root / "V10B97a.lean").write_text(f"""import WeilDefect.MasterRecon.V10B96a
namespace WeilDefect.MasterRecon.V10B97a
open V10B96a (entryError)
open V10B69a (dividedTrial)
open scoped InnerProduct
def centre : Fin 16 → List ℤ := ![{", ".join(rows)}]
theorem pilot_entries (i j : Fin 16) :
    ‖inner ℂ (V10B78a.archPole (dividedTrial i)) (dividedTrial j) -
        (((((centre i).getD j.val 0 : ℤ) : ℝ)/2^40 : ℝ) : ℂ)‖ ≤ entryError := by
  sorry
end WeilDefect.MasterRecon.V10B97a
""")
(root / "V10B99a.lean").write_text("""import WeilDefect.MasterRecon.V10B98a
namespace WeilDefect.MasterRecon.V10B99a
theorem residual_certificate : ∃ a : Fin 16 → Fin 16 → ℂ,
    ∑ i, ‖V10B78a.correctedLoad i (a i)‖^2 ≤ 21/50000 := by
  sorry
end WeilDefect.MasterRecon.V10B99a
""")
