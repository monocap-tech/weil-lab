import P21Universal
import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalTriangularCacheAssembly

namespace WeilDefect

set_option maxRecDepth 100000
set_option maxHeartbeats 0

/-! P22 candidates. The matrix portion uses the exact original NF702/NF703
objects and the P21 universal gates. The vector hypothesis is deliberately
explicit until its original source-bound certificate is restored. -/

theorem p22OriginalHSymm (i j : Fin 242) :
    nf702OriginalInputs.H i j = nf702OriginalInputs.H j i :=
  nf702InputH_symm i j

theorem p22OriginalASymm (i j : Fin 242) :
    nf703OriginalCache.A i j = nf703OriginalCache.A j i :=
  nf703CacheA_symm i j

theorem p22OriginalHDIdentity (i j : Fin 242) :
    nf703OriginalCache.HD i j =
      neutralNF626Dot (nf702OriginalInputs.H i)
        (fun k => nf702OriginalInputs.D k j) :=
  of_decide_eq_true (p21HDUniversal i j)

theorem p22OriginalLowerAIdentity (i j : Fin 242)
    (hij : j.val ≤ i.val) :
    nf703OriginalCache.A i j =
      neutralNF626Dot (fun k => nf702OriginalInputs.D k i)
        (fun k => nf703OriginalCache.HD k j) :=
  of_decide_eq_true (p21ALowerUniversal i j hij)

theorem p22OriginalAIdentity (i j : Fin 242) :
    nf703OriginalCache.A i j =
      neutralNF626Dot (fun k => nf702OriginalInputs.D k i)
        (fun k => nf703OriginalCache.HD k j) :=
  neutralNF704A_of_lower nf702OriginalInputs nf703OriginalCache
    p22OriginalHSymm p22OriginalASymm p22OriginalHDIdentity
    p22OriginalLowerAIdentity i j

theorem p22OriginalCacheCheck
    (hVec : ∀ i, nf703OriginalCache.vectorGate nf702OriginalInputs i = true) :
    nf703OriginalCache.check nf702OriginalInputs = true :=
  neutralNF704Cache_of_triangular nf702OriginalInputs nf703OriginalCache
    p22OriginalHSymm p22OriginalASymm nf702OriginalW
    p21HDUniversal p21ALowerUniversal hVec

theorem p22OriginalCacheValid
    (hVec : ∀ i, nf703OriginalCache.vectorGate nf702OriginalInputs i = true) :
    nf703OriginalCache.Valid nf702OriginalInputs :=
  nf703OriginalCache.check_sound nf702OriginalInputs
    (p22OriginalCacheCheck hVec)

#print axioms p22OriginalHSymm
#print axioms p22OriginalASymm
#print axioms p22OriginalHDIdentity
#print axioms p22OriginalLowerAIdentity
#print axioms p22OriginalAIdentity
#print axioms p22OriginalCacheCheck
#print axioms p22OriginalCacheValid

end WeilDefect
