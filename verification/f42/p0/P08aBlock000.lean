import P07cPackedPilot

namespace WeilDefect
set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem f42p08007HGate :
    (List.finRange 242).all (fun k =>
      decide (nf706H007 k = nf702OriginalInputs.H 7 k)) = true := by
  decide +kernel

theorem f42p08007H : nf706H007 = nf702OriginalInputs.H 7 := by
  funext k
  exact of_decide_eq_true ((List.all_eq_true.mp f42p08007HGate) k (by simp))

theorem f42p08007HDTargetGate :
    (List.finRange 8).all (fun j =>
      decide (nf706Block000HD007Target j = nf703OriginalCache.HD 7 (f42p07ix j))) = true := by
  decide +kernel

theorem f42p08007HDTarget (j : Fin 8) :
    nf706Block000HD007Target j = nf703OriginalCache.HD 7 (f42p07ix j) :=
  of_decide_eq_true ((List.all_eq_true.mp f42p08007HDTargetGate) j (by simp))

theorem f42p08007OriginalHD (j : Fin 8) :
    nf703OriginalCache.HDGate nf702OriginalInputs 7 (f42p07ix j) = true :=
  neutralNF704HD_of_packed_receipt nf702OriginalInputs nf703OriginalCache 7
    f42p07ix nf706H007 (fun j k => nf706Block000Y k j)
    nf706Block000HD007Target f42p08007H f42p07D f42p08007HDTarget
    nf706Block000HD007AllCoordinates j

theorem f42p08007HDOperandGate :
    (List.finRange 242).all (fun k =>
      decide (nf706HD007 k = nf703OriginalCache.HD k 7)) = true := by
  decide +kernel

theorem f42p08007HDOperand : nf706HD007 = fun k => nf703OriginalCache.HD k 7 := by
  funext k
  exact of_decide_eq_true ((List.all_eq_true.mp f42p08007HDOperandGate) k (by simp))

theorem f42p08007ATargetGate :
    (List.finRange 8).all (fun j =>
      decide (nf706Block000A007Target j = nf703OriginalCache.A (f42p07ix j) 7)) = true := by
  decide +kernel

theorem f42p08007ATarget (j : Fin 8) :
    nf706Block000A007Target j = nf703OriginalCache.A (f42p07ix j) 7 :=
  of_decide_eq_true ((List.all_eq_true.mp f42p08007ATargetGate) j (by simp))

theorem f42p08007OriginalA (j : Fin 8) :
    nf703OriginalCache.AGate nf702OriginalInputs (f42p07ix j) 7 = true :=
  neutralNF704A_of_packed_receipt nf702OriginalInputs nf703OriginalCache 7
    f42p07ix nf706HD007 (fun j k => nf706Block000Y k j)
    nf706Block000A007Target f42p08007HDOperand f42p07D f42p08007ATarget
    nf706Block000A007AllCoordinates j

theorem f42p08008HGate :
    (List.finRange 242).all (fun k =>
      decide (nf706H008 k = nf702OriginalInputs.H 8 k)) = true := by
  decide +kernel

theorem f42p08008H : nf706H008 = nf702OriginalInputs.H 8 := by
  funext k
  exact of_decide_eq_true ((List.all_eq_true.mp f42p08008HGate) k (by simp))

theorem f42p08008HDTargetGate :
    (List.finRange 8).all (fun j =>
      decide (nf706Block000HD008Target j = nf703OriginalCache.HD 8 (f42p07ix j))) = true := by
  decide +kernel

theorem f42p08008HDTarget (j : Fin 8) :
    nf706Block000HD008Target j = nf703OriginalCache.HD 8 (f42p07ix j) :=
  of_decide_eq_true ((List.all_eq_true.mp f42p08008HDTargetGate) j (by simp))

theorem f42p08008OriginalHD (j : Fin 8) :
    nf703OriginalCache.HDGate nf702OriginalInputs 8 (f42p07ix j) = true :=
  neutralNF704HD_of_packed_receipt nf702OriginalInputs nf703OriginalCache 8
    f42p07ix nf706H008 (fun j k => nf706Block000Y k j)
    nf706Block000HD008Target f42p08008H f42p07D f42p08008HDTarget
    nf706Block000HD008AllCoordinates j

theorem f42p08009HGate :
    (List.finRange 242).all (fun k =>
      decide (nf706H009 k = nf702OriginalInputs.H 9 k)) = true := by
  decide +kernel

theorem f42p08009H : nf706H009 = nf702OriginalInputs.H 9 := by
  funext k
  exact of_decide_eq_true ((List.all_eq_true.mp f42p08009HGate) k (by simp))

theorem f42p08009HDTargetGate :
    (List.finRange 8).all (fun j =>
      decide (nf706Block000HD009Target j = nf703OriginalCache.HD 9 (f42p07ix j))) = true := by
  decide +kernel

theorem f42p08009HDTarget (j : Fin 8) :
    nf706Block000HD009Target j = nf703OriginalCache.HD 9 (f42p07ix j) :=
  of_decide_eq_true ((List.all_eq_true.mp f42p08009HDTargetGate) j (by simp))

theorem f42p08009OriginalHD (j : Fin 8) :
    nf703OriginalCache.HDGate nf702OriginalInputs 9 (f42p07ix j) = true :=
  neutralNF704HD_of_packed_receipt nf702OriginalInputs nf703OriginalCache 9
    f42p07ix nf706H009 (fun j k => nf706Block000Y k j)
    nf706Block000HD009Target f42p08009H f42p07D f42p08009HDTarget
    nf706Block000HD009AllCoordinates j

#print axioms f42p08007HGate
#print axioms f42p08007H
#print axioms f42p08007HDTargetGate
#print axioms f42p08007HDTarget
#print axioms f42p08007OriginalHD
#print axioms f42p08007HDOperandGate
#print axioms f42p08007HDOperand
#print axioms f42p08007ATargetGate
#print axioms f42p08007ATarget
#print axioms f42p08007OriginalA
#print axioms f42p08008HGate
#print axioms f42p08008H
#print axioms f42p08008HDTargetGate
#print axioms f42p08008HDTarget
#print axioms f42p08008OriginalHD
#print axioms f42p08009HGate
#print axioms f42p08009H
#print axioms f42p08009HDTargetGate
#print axioms f42p08009HDTarget
#print axioms f42p08009OriginalHD
#print axioms f42p07OriginalHD006
#print axioms f42p07OriginalA006
#print axioms f42p07D
end WeilDefect
