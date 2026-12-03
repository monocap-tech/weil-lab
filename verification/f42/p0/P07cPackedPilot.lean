import WeilDefect.Arithmetic.ActualZetaOriginalPhysicalTriangularCacheAssembly
import WeilDefect.Generated.NF702Inputs.Data
import WeilDefect.Generated.NF703Cache.Data
import WeilDefect.Generated.NF706.Block000

namespace WeilDefect
set_option maxRecDepth 100000
set_option maxHeartbeats 0

def f42p07ix (j : Fin 8) : Fin 242 := ⟨j.val, by omega⟩

theorem f42p07HGate :
    (List.finRange 242).all (fun k =>
      decide (nf706H006 k = nf702OriginalInputs.H 6 k)) = true := by
  decide +kernel

theorem f42p07HDOperandGate :
    (List.finRange 242).all (fun k =>
      decide (nf706HD006 k = nf703OriginalCache.HD k 6)) = true := by
  decide +kernel

theorem f42p07DGate :
    (List.finRange 8).all (fun j =>
      (List.finRange 242).all (fun k =>
        decide (nf706Block000Y k j = nf702OriginalInputs.D k (f42p07ix j)))) = true := by
  decide +kernel

theorem f42p07HDTargetGate :
    (List.finRange 8).all (fun j =>
      decide (nf706Block000HD006Target j = nf703OriginalCache.HD 6 (f42p07ix j))) = true := by
  decide +kernel

theorem f42p07ATargetGate :
    (List.finRange 8).all (fun j =>
      decide (nf706Block000A006Target j = nf703OriginalCache.A (f42p07ix j) 6)) = true := by
  decide +kernel

theorem f42p07H : nf706H006 = nf702OriginalInputs.H 6 := by
  funext k
  exact of_decide_eq_true ((List.all_eq_true.mp f42p07HGate) k (by simp))

theorem f42p07HDOperand : nf706HD006 = fun k => nf703OriginalCache.HD k 6 := by
  funext k
  exact of_decide_eq_true ((List.all_eq_true.mp f42p07HDOperandGate) k (by simp))

theorem f42p07D (j : Fin 8) :
    (fun k => nf706Block000Y k j) = fun k => nf702OriginalInputs.D k (f42p07ix j) := by
  funext k
  have hj := (List.all_eq_true.mp f42p07DGate) j (by simp)
  exact of_decide_eq_true ((List.all_eq_true.mp hj) k (by simp))

theorem f42p07HDTarget (j : Fin 8) :
    nf706Block000HD006Target j = nf703OriginalCache.HD 6 (f42p07ix j) :=
  of_decide_eq_true ((List.all_eq_true.mp f42p07HDTargetGate) j (by simp))

theorem f42p07ATarget (j : Fin 8) :
    nf706Block000A006Target j = nf703OriginalCache.A (f42p07ix j) 6 :=
  of_decide_eq_true ((List.all_eq_true.mp f42p07ATargetGate) j (by simp))

theorem f42p07OriginalHD006 (j : Fin 8) :
    nf703OriginalCache.HDGate nf702OriginalInputs 6 (f42p07ix j) = true :=
  neutralNF704HD_of_packed_receipt nf702OriginalInputs nf703OriginalCache 6
    f42p07ix nf706H006 (fun j k => nf706Block000Y k j)
    nf706Block000HD006Target f42p07H f42p07D f42p07HDTarget
    nf706Block000HD006AllCoordinates j

theorem f42p07OriginalA006 (j : Fin 8) :
    nf703OriginalCache.AGate nf702OriginalInputs (f42p07ix j) 6 = true :=
  neutralNF704A_of_packed_receipt nf702OriginalInputs nf703OriginalCache 6
    f42p07ix nf706HD006 (fun j k => nf706Block000Y k j)
    nf706Block000A006Target f42p07HDOperand f42p07D f42p07ATarget
    nf706Block000A006AllCoordinates j

#print axioms f42p07HGate
#print axioms f42p07HDOperandGate
#print axioms f42p07DGate
#print axioms f42p07HDTargetGate
#print axioms f42p07ATargetGate
#print axioms f42p07H
#print axioms f42p07HDOperand
#print axioms f42p07D
#print axioms f42p07HDTarget
#print axioms f42p07ATarget
#print axioms f42p07OriginalHD006
#print axioms f42p07OriginalA006
end WeilDefect
