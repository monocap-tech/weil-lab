import WeilDefect.MasterRecon.V10B95a
import WeilDefect.MasterRecon.V10B93a

/-! V10B96a: from integer data to the pilot matrix. Integer coefficient lists
for the shifted Legendre polynomials and the pilot columns, recurrence checks
for the harmonic, moment and kernel tables, and the identity expressing each
pilot entry through one integer row computation, with the Archimedean
constant replaced by its rational approximation and a proved error. The
theorems are conditional on the data checks; no pilot number is certified
here, and no residual or positivity statement is made. -/
namespace WeilDefect.MasterRecon.V10B96a
open MeasureTheory Set Polynomial
open scoped Polynomial InnerProduct
open V10B45a (denom trialBank)
open V10B81a (archConst)
open V10B84a (harmonicOp reflectPoly pilotPoly)
open V10B85a (denomR)
open V10B87a (qPoly termCoeff kernelPoly listPoly)
open V10B89a (antideriv frozenMoment expTaylor)
open V10B91a (logMoment closedPoly closedExact matrixValue)
open V10B95a (addL negL smulL mulL dotL compL kernL contractL P Jw)
open V10B69a (dividedTrial)

/-! Computable data operations. -/

def goL (n : ℕ) : ℕ → ℤ → ℕ → List ℤ
  | _, _, 0 => []
  | k, c, count+1 =>
    c :: goL n (k+1) (c * (-(((n:ℤ) - k) * ((n:ℤ) + k + 1))) / (((k:ℤ)+1)^2)) count

def legL (n : ℕ) : List ℤ := goL n 0 1 (n+1)

def combL : List ℤ → ℕ → List ℤ
  | [], _ => []
  | c :: cs, k =>
    addL (smulL (if k % 2 = 0 then c else -c) (legL k)) (combL cs (k+1))

def pilotL (j : ℕ) : List ℤ := combL (trialBank[j]?.getD []) 0

def checkH (S : ℤ) : ℕ → List ℤ → Bool
  | k, a :: b :: rest =>
    (2 * ((k:ℤ)+1) * (b - a) == S) && checkH S (k+1) (b :: rest)
  | _, _ => true

def checkDiv (f : ℕ → ℤ) (c : ℤ) : ℕ → List ℤ → Bool
  | _, [] => true
  | k, a :: rest => (a * f k == c) && checkDiv f c (k+1) rest

def checkChain (i : ℕ) : ℕ → List ℤ → Bool
  | m, a :: b :: rest =>
    (b * ((i:ℤ)+m+2) == a * ((m:ℤ)+1)) && checkChain i (m+1) (b :: rest)
  | _, _ => true

def qData : List (ℤ × ℕ) := [((1 : ℤ), 4),
  ((-1 : ℤ), 48),
  ((-1 : ℤ), 32),
  ((7 : ℤ), 11520),
  ((5 : ℤ), 1536),
  ((-31 : ℤ), 1935360),
  ((-61 : ℤ), 184320),
  ((127 : ℤ), 309657600),
  ((277 : ℤ), 8257536),
  ((-73 : ℤ), 7007109120),
  ((-50521 : ℤ), 14863564800),
  ((1414477 : ℤ), 5356234211328000),
  ((540553 : ℤ), 1569592442880),
  ((-8191 : ℤ), 1224282105446400),
  ((-199360981 : ℤ), 5713316492083200),
  ((16931177 : ℤ), 99901419804426240000),
  ((3878302429 : ℤ), 1096956766479974400),
  ((-5749691557 : ℤ), 1339318394466059943936000),
  ((-2404879675441 : ℤ), 6713375410857443328000),
  ((91546277357 : ℤ), 841857276521523393331200000),
  ((14814847529501 : ℤ), 408173224980132554342400),
  ((-3324754717 : ℤ), 1207026536726963410698240000),
  ((-69348874393137901 : ℤ), 18857602994082124010618880000),
  ((1982765468311237 : ℤ), 28417653407961997599042227404800000),
  ((238685140977801337 : ℤ), 640578267860512766391484416000),
  ((-22076500342261 : ℤ), 12491276223279998944633946112000000),
  ((-4087072509293123892361 : ℤ), 108257727268426657520160866304000000),
  ((65053034220152267 : ℤ), 1453128007734481248656330713989120000000),
  ((13181680435827682794403 : ℤ), 3446014392207602235168067996876800000)]

def checkKern (S : ℤ) : ℕ → List (ℤ × ℕ) → List (List ℤ) → Bool
  | _, [], [] => true
  | i, (num, den) :: qs, row :: rows =>
    (row.headD 0 * ((den:ℤ) * ((i:ℤ)+1) * 2^(i+1)) == S * num) &&
      (den != 0) && (row.length == 160) && checkChain i 0 row &&
      checkKern S (i+1) qs rows
  | _, _, _ => false

def expPlus : List ℤ :=
  [9327679927, 2331919982, 291489996, 24290840, 1518160, 75936, 3136, 128]

def expMinus : List ℤ :=
  [11976978105, -2994244526, 374280564, -31190040, 1949360, -97440, 4032, -128]

def expScale : ℤ := 10569646080

/-- The integer action: `S` times the frozen action with the rational constant. -/
def actionL (sc : ℤ) (sh : List ℤ) (T : List (List ℤ)) (p r : List ℤ) : List ℤ :=
  addL (smulL sc p) (addL (mulL sh p) (addL (compL (mulL sh r))
    (negL (addL (kernL T p) (compL (kernL T r))))))

def rowW (sc : ℤ) (sh : List ℤ) (T : List (List ℤ)) (mom1 p r : List ℤ) : List ℤ :=
  contractL (actionL sc sh T p r) mom1 160

def entryL (S L : ℤ) (w lw lr q s : List ℤ) : ℤ :=
  2 * L * dotL w q + S * (dotL lw q + dotL lr s)

noncomputable section

/-! Legendre lists and pilot columns. -/

def legF (n k : ℕ) : ℤ := (-1)^k * (n.choose k : ℤ) * ((n+k).choose n : ℤ)

theorem legF_step (n k : ℕ) (hk : k ≤ n) :
    legF n k * (-(((n:ℤ) - k) * ((n:ℤ) + k + 1))) =
      legF n (k+1) * (((k:ℤ)+1)^2) := by
  have hA : (n.choose (k+1) : ℤ) * ((k:ℤ)+1) = (n.choose k : ℤ) * ((n:ℤ) - k) := by
    have h := Nat.choose_succ_right_eq n k
    have h' := congrArg (fun x : ℕ => (x:ℤ)) h
    push_cast [Nat.cast_sub hk] at h'
    exact h'
  have hB : ((n+k).choose n : ℤ) * ((n:ℤ)+k+1) =
      ((n+k+1).choose n : ℤ) * ((k:ℤ)+1) := by
    have h := Nat.choose_mul_succ_eq (n+k) n
    have he : n+k+1-n = k+1 := by omega
    rw [he] at h
    have h' := congrArg (fun x : ℕ => (x:ℤ)) h
    push_cast at h'
    exact h'
  have hn : n+(k+1) = n+k+1 := by omega
  unfold legF
  rw [hn, pow_succ]
  linear_combination
    (-(-1:ℤ)^k * ((n.choose k : ℤ) * ((n:ℤ) - k))) * hB +
    ((-1:ℤ)^k * (((n+k+1).choose n : ℤ) * ((k:ℤ)+1))) * hA

theorem goL_getD (n k count i : ℕ) (hk : k + count ≤ n+1) (hi : i < count) :
    (goL n k (legF n k) count).getD i 0 = legF n (k+i) := by
  induction count generalizing k i with
  | zero => omega
  | succ count ih =>
    cases i with
    | zero => simp [goL]
    | succ i =>
      have hkn : k ≤ n := by omega
      have hnz : (((k:ℤ)+1)^2) ≠ 0 := pow_ne_zero 2 (by omega)
      have hstep : legF n k * (-(((n:ℤ) - k) * ((n:ℤ) + k + 1))) / (((k:ℤ)+1)^2) =
          legF n (k+1) := by
        rw [legF_step n k hkn, Int.mul_ediv_cancel _ hnz]
      have he : k+(i+1) = (k+1)+i := by omega
      rw [goL, hstep, List.getD_cons_succ, he]
      exact ih (k+1) i (by omega) (by omega)

theorem goL_length (n k : ℕ) (c : ℤ) (count : ℕ) :
    (goL n k c count).length = count := by
  induction count generalizing k c with
  | zero => rfl
  | succ count ih => simp [goL, ih]

theorem legL_value (n : ℕ) : P (legL n) = V10B39a.shiftedReal n := by
  ext i
  have hz : legF n 0 = 1 := by simp [legF]
  have hm : (V10B39a.shiftedReal n).coeff i = ((legF n i : ℤ) : ℝ) := by
    unfold V10B39a.shiftedReal legF
    rw [coeff_map, coeff_shiftedLegendre]
    simp
  rw [V10B95a.coeff_P, hm]
  congr 1
  unfold legL
  by_cases hi : i < n+1
  · have h := goL_getD n 0 (n+1) i (by omega) hi
    rw [hz, zero_add] at h
    exact h
  · rw [List.getD_eq_default _ 0 (by rw [goL_length]; omega)]
    unfold legF
    rw [Nat.choose_eq_zero_of_lt (by omega : n < i)]
    simp

theorem comb_value (cs : List ℤ) (k : ℕ) :
    P (combL cs k) = ∑ i ∈ Finset.range cs.length,
      Polynomial.C (((cs.getD i 0 : ℤ) : ℝ) * (-1)^(k+i)) *
        V10B39a.shiftedReal (k+i) := by
  induction cs generalizing k with
  | nil => simp [combL, P]
  | cons c cs ih =>
    have hs : (((if k % 2 = 0 then c else -c) : ℤ) : ℝ) = (c:ℝ) * (-1)^k := by
      split
      · rename_i h
        rw [(Nat.even_iff.mpr h).neg_one_pow, mul_one]
      · rename_i h
        have ho : Odd k := Nat.odd_iff.mpr (by omega)
        rw [ho.neg_one_pow, Int.cast_neg, mul_neg, mul_one]
    rw [combL, V10B95a.P_addL, V10B95a.P_smulL, legL_value, hs, ih,
      List.length_cons, Finset.sum_range_succ', add_comm]
    refine congrArg₂ (· + ·) (Finset.sum_congr rfl (fun i _ => ?_)) ?_
    · have he : k+1+i = k+(i+1) := by omega
      rw [he, List.getD_cons_succ]
    · rw [List.getD_cons_zero, add_zero]

theorem row_substitution (i : ℕ) :
    (V10B52a.physicalRow i).comp (Polynomial.C (1/2) * X - Polynomial.C (1/4)) =
      Polynomial.C ((-1:ℝ)^i) * V10B39a.shiftedReal i := by
  have h : V10B52a.affine.comp
      (Polynomial.C (1/2) * X - Polynomial.C (1/4)) = X := by
    apply Polynomial.funext
    intro z
    simp [V10B52a.affine]
    ring
  unfold V10B52a.physicalRow
  rw [mul_comp, C_comp, comp_assoc, h, comp_X]

theorem pilot_value (j : Fin 16) : P (pilotL j.val) = pilotPoly j := by
  have hlen : (trialBank[j.val]?.getD []).length = 160 := by
    have hs := V10B45a.bank_shape
    have hj : j.val < trialBank.length := by rw [hs.1]; exact j.isLt
    rw [List.getElem?_eq_getElem hj, Option.getD_some]
    exact beq_iff_eq.mp (List.all_eq_true.mp hs.2 _ (List.getElem_mem hj))
  unfold pilotL
  rw [comb_value, hlen]
  unfold V10B84a.pilotPoly V10B66a.trialPoly
  rw [show ∀ (f : ℕ → ℝ[X]) (g : ℝ[X]),
      (∑ i ∈ Finset.range 160, f i).comp g = ∑ i ∈ Finset.range 160, (f i).comp g
      from fun f g => by simp only [Polynomial.comp, eval₂_finsetSum]]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [mul_comp, C_comp, row_substitution, zero_add, ← mul_assoc, ← map_mul]
  have hv : (trialBank[j.val]?.getD []).getD i 0 = V10B45a.v j i := by
    unfold V10B45a.v
    rw [List.getD_eq_getElem?_getD]
  rw [hv]

/-! Table checks. -/

theorem harmonic_table (S : ℤ) (sh : List ℤ) (h0 : sh.getD 0 0 = 0)
    (hc : checkH S 0 sh = true) :
    ∀ k < sh.length, ((sh.getD k 0 : ℤ) : ℝ) = ((S:ℝ)/2) * (harmonic k : ℝ) := by
  have step : ∀ (l : List ℤ) (j : ℕ), checkH S j l = true →
      ∀ k, k+1 < l.length →
        2 * (((j+k : ℕ):ℤ)+1) * (l.getD (k+1) 0 - l.getD k 0) = S := by
    intro l
    induction l with
    | nil => intro j _ k hk; simp at hk
    | cons a l ih =>
      intro j h k hk
      cases l with
      | nil => simp at hk
      | cons b rest =>
        rw [checkH, Bool.and_eq_true] at h
        cases k with
        | zero => simpa using h.1
        | succ k =>
          have he : j+(k+1) = (j+1)+k := by omega
          rw [he]
          simpa using ih (j+1) h.2 k (by simpa using hk)
  intro k
  induction k with
  | zero =>
    intro _
    rw [h0]
    simp [harmonic_zero]
  | succ k ih =>
    intro hk
    have h := step sh 0 hc k hk
    rw [zero_add] at h
    have h' := congrArg (fun x : ℤ => (x:ℝ)) h
    push_cast at h'
    have hp := ih (by omega)
    have hne : ((k:ℝ)+1) ≠ 0 := by positivity
    rw [harmonic_succ]
    push_cast
    have e : 2*((k:ℝ)+1) * ((S:ℝ)/2 * ((harmonic k : ℝ) + ((k:ℝ)+1)⁻¹)) =
        2*((k:ℝ)+1) * ((S:ℝ)/2 * (harmonic k : ℝ)) + (S:ℝ) := by
      rw [mul_add ((S:ℝ)/2), mul_add (2*((k:ℝ)+1))]
      congr 1
      field_simp
    have hne2 : 2*((k:ℝ)+1) ≠ 0 := mul_ne_zero two_ne_zero hne
    apply mul_left_cancel₀ hne2
    rw [e]
    rw [hp] at h'
    linear_combination h'

theorem checkDiv_value (f : ℕ → ℤ) (c : ℤ) (l : List ℤ) (j : ℕ)
    (h : checkDiv f c j l = true) :
    ∀ k < l.length, l.getD k 0 * f (j+k) = c := by
  induction l generalizing j with
  | nil => intro k hk; simp at hk
  | cons a l ih =>
    intro k hk
    rw [checkDiv, Bool.and_eq_true] at h
    cases k with
    | zero => simpa using h.1
    | succ k =>
      have he : j+(k+1) = (j+1)+k := by omega
      rw [he]
      simpa using ih (j+1) h.2 k (by simpa using hk)

theorem moment_table (L : ℤ) (n : ℕ) (m : List ℤ)
    (h : checkDiv (fun k => ((k:ℤ)+1)^n) (L^n) 0 m = true) :
    ∀ k < m.length, ((m.getD k 0 : ℤ) : ℝ) = (L:ℝ)^n * (1/((k:ℝ)+1)^n) := by
  intro k hk
  have h1 := checkDiv_value _ _ m 0 h k hk
  rw [zero_add] at h1
  have h2 := congrArg (fun x : ℤ => (x:ℝ)) h1
  push_cast at h2
  have hne : ((k:ℝ)+1)^n ≠ 0 := pow_ne_zero n (by positivity)
  rw [← h2]
  field_simp

theorem term_zero (i : ℕ) : termCoeff i 0 = 1/(((i:ℝ)+1) * 2^(i+1)) := by
  unfold termCoeff
  have hf : ((i+0+1).factorial : ℝ) = ((i:ℝ)+1) * (i.factorial:ℝ) := by
    rw [Nat.add_zero, Nat.factorial_succ]
    push_cast
    ring
  have h1 : (i.factorial:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero i)
  have h2 : ((i:ℝ)+1) ≠ 0 := by positivity
  rw [hf, Nat.factorial_zero, Nat.cast_one, mul_one]
  field_simp <;> ring

theorem term_step (i n : ℕ) :
    termCoeff i (n+1) * ((i:ℝ)+n+2) = termCoeff i n * ((n:ℝ)+1) := by
  unfold termCoeff
  have hf : ((i+(n+1)+1).factorial : ℝ) =
      ((i:ℝ)+n+2) * ((i+n+1).factorial:ℝ) := by
    have he : i+(n+1)+1 = (i+n+1)+1 := by omega
    rw [he, Nat.factorial_succ]
    push_cast
    ring
  have hg : ((n+1).factorial : ℝ) = ((n:ℝ)+1) * (n.factorial:ℝ) := by
    rw [Nat.factorial_succ]
    push_cast
    ring
  have h1 : ((i+n+1).factorial:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _)
  have h2 : ((i:ℝ)+n+2) ≠ 0 := by positivity
  rw [hf, hg]
  field_simp <;> ring

theorem chain_value (i : ℕ) (x : ℝ) (row : List ℤ) (m : ℕ)
    (h : checkChain i m row = true)
    (h0 : 0 < row.length → ((row.getD 0 0 : ℤ) : ℝ) = x * termCoeff i m) :
    ∀ k < row.length, ((row.getD k 0 : ℤ) : ℝ) = x * termCoeff i (m+k) := by
  induction row generalizing m with
  | nil => intro k hk; simp at hk
  | cons a l ih =>
    intro k hk
    cases k with
    | zero => simpa using h0 (by simp)
    | succ k =>
      cases l with
      | nil => simp at hk
      | cons b rest =>
        rw [checkChain, Bool.and_eq_true] at h
        have hb : ((b:ℤ):ℝ) = x * termCoeff i (m+1) := by
          have h1 := beq_iff_eq.mp h.1
          have h2 := congrArg (fun z : ℤ => (z:ℝ)) h1
          push_cast at h2
          have ha : ((a:ℤ):ℝ) = x * termCoeff i m := by simpa using h0 (by simp)
          have hne : ((i:ℝ)+m+2) ≠ 0 := by positivity
          apply mul_right_cancel₀ hne
          rw [h2, ha, mul_assoc, mul_assoc, term_step]
        have he : m+(k+1) = (m+1)+k := by omega
        rw [he, List.getD_cons_succ]
        exact ih (m+1) h.2 (fun _ => by simpa using hb) k (by simpa using hk)

theorem checkKern_value (S : ℤ) (qs : List (ℤ × ℕ)) (rows : List (List ℤ)) (j : ℕ)
    (h : checkKern S j qs rows = true) :
    rows.length = qs.length ∧
    ∀ i < rows.length, (rows.getD i []).length = 160 ∧
      ∀ n < 160, (((rows.getD i []).getD n 0 : ℤ) : ℝ) =
        (S:ℝ) * (((qs.getD i (0,1)).1 : ℝ) / ((qs.getD i (0,1)).2 : ℝ) *
          termCoeff (j+i) n) := by
  induction qs generalizing rows j with
  | nil =>
    cases rows with
    | nil => exact ⟨rfl, fun i hi => by simp at hi⟩
    | cons r rs => simp [checkKern] at h
  | cons q qs ih =>
    obtain ⟨num, den⟩ := q
    cases rows with
    | nil => simp [checkKern] at h
    | cons row rows =>
      simp only [checkKern, Bool.and_eq_true, beq_iff_eq, bne_iff_ne] at h
      obtain ⟨⟨⟨⟨hhead, hden⟩, hlen⟩, hchain⟩, hrest⟩ := h
      have hr := ih rows (j+1) hrest
      refine ⟨by simp [hr.1], fun i hi => ?_⟩
      cases i with
      | zero =>
        refine ⟨by simpa using hlen, fun n hn => ?_⟩
        have hdenR : (den:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hden
        have h0 : ((row.getD 0 0 : ℤ) : ℝ) =
            ((S:ℝ) * ((num:ℝ)/(den:ℝ))) * termCoeff j 0 := by
          have h1 := congrArg (fun z : ℤ => (z:ℝ)) hhead
          push_cast at h1
          have hh : row.headD 0 = row.getD 0 0 := by cases row <;> rfl
          rw [hh] at h1
          have h2 : ((j:ℝ)+1) ≠ 0 := by positivity
          have h3 : (2:ℝ)^(j+1) ≠ 0 := pow_ne_zero _ two_ne_zero
          have hne : (den:ℝ) * ((j:ℝ)+1) * 2^(j+1) ≠ 0 :=
            mul_ne_zero (mul_ne_zero hdenR h2) h3
          apply mul_right_cancel₀ hne
          rw [h1, term_zero]
          field_simp
        have hv := chain_value j _ row 0 hchain (fun _ => h0) n (by omega)
        rw [zero_add] at hv
        simp only [List.getD_cons_zero, add_zero]
        rw [hv]
        ring
      | succ i =>
        have hv := hr.2 i (by simpa using hi)
        have he : j+(i+1) = (j+1)+i := by omega
        rw [he]
        simpa using hv

set_option maxHeartbeats 2000000 in
theorem q_data :
    V10B27a.qCoeffs = qData.map (fun a => (a.1:ℝ)/(a.2:ℝ)) := by
  simp only [V10B27a.qCoeffs, qData, List.map_cons, List.map_nil]
  norm_num

theorem q_coeff (i : ℕ) :
    qPoly.coeff i = ((qData.getD i (0,1)).1 : ℝ) / ((qData.getD i (0,1)).2 : ℝ) := by
  unfold V10B87a.qPoly
  rw [V10B95a.coeff_listPoly, q_data, List.getD_eq_getElem?_getD,
    List.getElem?_map, List.getD_eq_getElem?_getD]
  cases qData[i]? <;> simp

theorem kernel_table (S : ℤ) (T : List (List ℤ)) (p : List ℤ)
    (h : checkKern S 0 qData T = true) (hp : p.length = 160) :
    P (kernL T p) = Polynomial.C (S:ℝ) * kernelPoly (P p) := by
  have hv := checkKern_value S qData T 0 h
  have hT : T.length = 29 := by rw [hv.1]; rfl
  have hq : qPoly.natDegree + 1 ≤ T.length := by
    have hd : qPoly.natDegree ≤ 28 := by
      rw [natDegree_le_iff_coeff_eq_zero]
      intro i hi
      rw [q_coeff, List.getD_eq_default _ _ (by
        have : qData.length = 29 := rfl
        omega)]
      simp
    omega
  refine V10B95a.kernel_value T p (S:ℝ) hq (fun i hi => ?_) (fun i hi n hn => ?_)
  · rw [(hv.2 i hi).1, hp]
  · rw [(hv.2 i hi).2 n (by omega), zero_add, q_coeff]

/-! The integer action and entry. -/

theorem action_value (S sc : ℤ) (sh : List ℤ) (T : List (List ℤ)) (p r : List ℤ)
    (c : ℝ) (hsc : (sc:ℝ) = (S:ℝ) * c)
    (h0 : sh.getD 0 0 = 0) (hH : checkH S 0 sh = true) (hsh : sh.length = 160)
    (hK : checkKern S 0 qData T = true) (hp : p.length = 160)
    (hr : r.length = 160) (hpr : r = compL p) :
    P (actionL sc sh T p r) = Polynomial.C (S:ℝ) *
      (Polynomial.C c * P p +
        Polynomial.C (1/2) * (harmonicOp (P p) +
          (harmonicOp (reflectPoly (P p))).comp (1 - X)) -
        kernelPoly (P p) - (kernelPoly (reflectPoly (P p))).comp (1 - X)) := by
  have hR : P r = reflectPoly (P p) := by
    rw [hpr, V10B95a.P_comp]
    rfl
  have htab := harmonic_table S sh h0 hH
  have hharm : ∀ a : List ℤ, a.length = 160 →
      P (mulL sh a) = Polynomial.C ((S:ℝ)/2) * harmonicOp (P a) := by
    intro a ha
    exact V10B95a.harmonic_value sh a _ (by omega) (fun k hk => htab k (by omega))
  unfold actionL
  simp only [V10B95a.P_addL, V10B95a.P_smulL, V10B95a.P_comp, V10B95a.P_negL]
  rw [hharm p hp, hharm r hr, kernel_table S T p hK hp,
    kernel_table S T r hK hr, hR, hsc]
  have hhalf : Polynomial.C ((S:ℝ)/2) = Polynomial.C (S:ℝ) * Polynomial.C (1/2) := by
    rw [← map_mul]
    congr 1
    ring
  rw [hhalf, map_mul]
  simp only [mul_comp, C_comp]
  ring

theorem length_addL (a b : List ℤ) :
    (addL a b).length = max a.length b.length := by
  induction a generalizing b with
  | nil => simp [addL]
  | cons x a ih =>
    cases b with
    | nil => simp [addL]
    | cons y b =>
      simp only [addL, List.length_cons, ih]
      omega

theorem length_negL (a : List ℤ) : (negL a).length = a.length := by
  simp [negL]

theorem length_compL (a : List ℤ) : (compL a).length = a.length := by
  induction a with
  | nil => rfl
  | cons c cs ih =>
    simp only [compL, length_addL, length_negL, List.length_cons,
      List.length_nil, ih]
    omega

theorem length_kernL (T : List (List ℤ)) (p : List ℤ) :
    (kernL T p).length ≤ T.length + p.length := by
  induction T with
  | nil => simp [kernL]
  | cons t T ih =>
    simp only [kernL, List.length_cons, length_addL, mulL, List.length_zipWith]
    omega

theorem length_actionL (sc : ℤ) (sh : List ℤ) (T : List (List ℤ)) (p r : List ℤ)
    (hsh : sh.length = 160) (hT : T.length = 29) (hp : p.length = 160)
    (hr : r.length = 160) : (actionL sc sh T p r).length ≤ 189 := by
  have h1 := length_kernL T p
  have h2 := length_kernL T r
  have h3 : (smulL sc p).length = 160 := by simp [smulL, hp]
  have h4 : (mulL sh p).length = 160 := by simp [mulL, hsh, hp]
  have h5 : (mulL sh r).length = 160 := by simp [mulL, hsh, hr]
  unfold actionL
  simp only [length_addL, length_negL, length_compL, h3, h4, h5]
  omega

/-! Entry identity. -/

theorem dotL_comm (x y : List ℤ) : dotL x y = dotL y x := by
  induction x generalizing y with
  | nil => cases y <;> rfl
  | cons u x ih =>
    cases y with
    | nil => rfl
    | cons v y => simp only [dotL, ih y, mul_comm]

structure Tables where
  S : ℤ
  L : ℤ
  sc : ℤ
  sh : List ℤ
  T : List (List ℤ)
  mom1 : List ℤ
  mom2 : List ℤ

def tablesOK (t : Tables) : Bool :=
  decide (0 < t.S) && decide (0 < t.L) &&
  (t.sc * 10000000 == t.S * (-17219455)) &&
  (t.sh.getD 0 0 == 0) && checkH t.S 0 t.sh && (t.sh.length == 160) &&
  checkKern t.S 0 qData t.T &&
  checkDiv (fun k => ((k:ℤ)+1)^1) (t.L^1) 0 t.mom1 && (t.mom1.length == 350) &&
  checkDiv (fun k => ((k:ℤ)+1)^2) (t.L^2) 0 t.mom2 && (t.mom2.length == 320)

structure TableFacts (t : Tables) : Prop where
  hS : (0:ℝ) < (t.S:ℝ)
  hL : (0:ℝ) < (t.L:ℝ)
  hsc : (t.sc:ℝ) = (t.S:ℝ) * (-(17219455:ℝ)/10000000)
  h0 : t.sh.getD 0 0 = 0
  hH : checkH t.S 0 t.sh = true
  hsh : t.sh.length = 160
  hK : checkKern t.S 0 qData t.T = true
  h1 : ∀ k < t.mom1.length,
    ((t.mom1.getD k 0 : ℤ) : ℝ) = (t.L:ℝ) * (1/((k:ℝ)+1))
  l1 : t.mom1.length = 350
  h2 : ∀ k < t.mom2.length,
    ((t.mom2.getD k 0 : ℤ) : ℝ) = (t.L:ℝ)^2 * (1/((k:ℝ)+1)^2)
  l2 : t.mom2.length = 320

theorem tables_facts (t : Tables) (h : tablesOK t = true) : TableFacts t := by
  simp only [tablesOK, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hS, hL⟩, hsc⟩, h0⟩, hH⟩, hsh⟩, hK⟩, h1⟩, l1⟩, h2⟩, l2⟩ := h
  refine ⟨Int.cast_pos.mpr hS, Int.cast_pos.mpr hL, ?_, h0, hH, hsh, hK, ?_, l1,
    ?_, l2⟩
  · have h' := congrArg (fun z : ℤ => (z:ℝ)) hsc
    push_cast at h'
    linear_combination h' / 10000000
  · intro k hk
    have := moment_table t.L 1 t.mom1 h1 k hk
    simpa only [pow_one] using this
  · exact moment_table t.L 2 t.mom2 h2

def columnOK (j : ℕ) (p r : List ℤ) : Bool :=
  (p == pilotL j) && (r == compL p) && (p.length == 160)

theorem column_facts (j : Fin 16) (p r : List ℤ) (h : columnOK j.val p r = true) :
    P p = pilotPoly j ∧ r = compL p ∧ p.length = 160 ∧ r.length = 160 ∧
      P r = reflectPoly (pilotPoly j) := by
  simp only [columnOK, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨hp, hr⟩, hl⟩ := h
  have h1 : P p = pilotPoly j := by rw [hp, pilot_value]
  refine ⟨h1, hr, hl, by rw [hr, length_compL, hl], ?_⟩
  rw [hr, V10B95a.P_comp, h1]
  rfl

theorem closed_row (t : Tables) (ht : TableFacts t) (i j : Fin 16)
    (p r q s : List ℤ) (hi : columnOK i.val p r = true)
    (hj : columnOK j.val q s = true) :
    ((entryL t.S t.L (rowW t.sc t.sh t.T t.mom1 p r)
        (contractL p t.mom2 160) (contractL r t.mom2 160) q s : ℤ) : ℝ) =
      4 * (t.S:ℝ) * (t.L:ℝ)^2 *
        (closedExact i j - (archConst - (-(17219455:ℝ)/10000000)) *
          ((1/2) * Jw (fun k => 1/((k:ℝ)+1)) (pilotPoly i * pilotPoly j))) := by
  obtain ⟨hPp, hpr, hlp, hlr, hPr⟩ := column_facts i p r hi
  obtain ⟨hPq, hqs, hlq, hls, hPs⟩ := column_facts j q s hj
  set c0 : ℝ := -(17219455:ℝ)/10000000 with hc0
  set A : ℝ[X] := Polynomial.C c0 * pilotPoly i +
      Polynomial.C (1/2) * (harmonicOp (pilotPoly i) +
        (harmonicOp (reflectPoly (pilotPoly i))).comp (1 - X)) -
      kernelPoly (pilotPoly i) -
      (kernelPoly (reflectPoly (pilotPoly i))).comp (1 - X) with hA
  have hact : P (actionL t.sc t.sh t.T p r) = Polynomial.C (t.S:ℝ) * A := by
    rw [action_value t.S t.sc t.sh t.T p r c0 ht.hsc ht.h0 ht.hH ht.hsh ht.hK
      hlp hlr hpr, hPp]
  have hT : t.T.length = 29 := by
    rw [(checkKern_value _ _ _ _ ht.hK).1]
    rfl
  have hal := length_actionL t.sc t.sh t.T p r ht.hsh hT hlp hlr
  have hw : ((dotL q (rowW t.sc t.sh t.T t.mom1 p r) : ℤ) : ℝ) =
      (t.L:ℝ) * ((t.S:ℝ) * Jw (fun k => 1/((k:ℝ)+1)) (A * pilotPoly j)) := by
    unfold rowW
    rw [← hlq, V10B95a.contract_value _ q t.mom1 (fun k => 1/((k:ℝ)+1)) (t.L:ℝ)
      (by rw [ht.l1]; omega) ht.h1, hact, hPq, mul_assoc,
      V10B95a.Jw_C_mul]
  have hm : ∀ a b : List ℤ, a.length = 160 → b.length = 160 →
      ((dotL b (contractL a t.mom2 160) : ℤ) : ℝ) =
        (t.L:ℝ)^2 * Jw (fun k => 1/((k:ℝ)+1)^2) (P a * P b) := by
    intro a b ha hb
    rw [← hb]
    exact V10B95a.contract_value a b t.mom2 (fun k => 1/((k:ℝ)+1)^2) ((t.L:ℝ)^2)
      (by rw [ht.l2]; omega) ht.h2
  have hlog : ∀ u : ℝ[X], logMoment u = -Jw (fun k => 1/((k:ℝ)+1)^2) u := by
    intro u
    rw [V10B95a.logMoment_eq, V10B95a.Jw_range, V10B95a.Jw_range,
      ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl (fun k _ => by ring)
  have hrefl : (pilotPoly i * pilotPoly j).comp (1 - X) =
      reflectPoly (pilotPoly i) * reflectPoly (pilotPoly j) := by
    rw [mul_comp]
    rfl
  have hsplit : closedPoly i j = A * pilotPoly j +
      Polynomial.C (archConst - c0) * (pilotPoly i * pilotPoly j) := by
    unfold V10B91a.closedPoly
    rw [hA, map_sub]
    ring
  have hexact : closedExact i j =
      (1/2) * (Jw (fun k => 1/((k:ℝ)+1)) (A * pilotPoly j) +
        (archConst - c0) * Jw (fun k => 1/((k:ℝ)+1)) (pilotPoly i * pilotPoly j) +
        (Jw (fun k => 1/((k:ℝ)+1)^2) (pilotPoly i * pilotPoly j) +
          Jw (fun k => 1/((k:ℝ)+1)^2)
            (reflectPoly (pilotPoly i) * reflectPoly (pilotPoly j))) / 2) := by
    unfold V10B91a.closedExact
    rw [V10B95a.antideriv_difference, hsplit, map_add, V10B95a.Jw_C_mul,
      hrefl, hlog, hlog]
    ring
  unfold entryL
  rw [dotL_comm (rowW t.sc t.sh t.T t.mom1 p r) q,
    dotL_comm (contractL p t.mom2 160) q, dotL_comm (contractL r t.mom2 160) s]
  simp only [Int.cast_add, Int.cast_mul, Int.cast_ofNat]
  rw [hw, hm p q hlp hlq, hm r s hlr hls, hPp, hPq, hPr, hPs, hexact]
  ring

/-! Pole moments and the Gram value. -/

def taylorZ (a : ℝ) : ℝ[X] :=
  ∑ m ∈ Finset.range 8,
    Polynomial.C (a^m / (m.factorial:ℝ)) *
      (Polynomial.C (1/2) * X - Polynomial.C (1/4))^m

theorem expPlus_value : P expPlus = Polynomial.C (expScale:ℝ) * taylorZ (1/2) := by
  apply Polynomial.funext
  intro z
  simp [expPlus, expScale, taylorZ, P, eval_finsetSum, Finset.sum_range_succ,
    Nat.factorial]
  ring

theorem expMinus_value : P expMinus = Polynomial.C (expScale:ℝ) * taylorZ (-1/2) := by
  apply Polynomial.funext
  intro z
  simp [expMinus, expScale, taylorZ, P, eval_finsetSum, Finset.sum_range_succ,
    Nat.factorial]
  ring

theorem taylorZ_eval (a z : ℝ) :
    (taylorZ a).eval z = expTaylor a (z/2 - 1/4) := by
  unfold taylorZ V10B89a.expTaylor
  rw [eval_finsetSum]
  refine Finset.sum_congr rfl (fun m _ => ?_)
  simp only [eval_mul, eval_C, eval_pow, eval_sub, eval_X]
  rw [mul_pow]
  have h : (1/2:ℝ) * z - 1/4 = z/2 - 1/4 := by ring
  rw [h]
  ring

theorem frozenMoment_Jw (j : Fin 16) (a : ℝ) :
    frozenMoment j a =
      (1/2) * Jw (fun k => 1/((k:ℝ)+1)) (taylorZ a * pilotPoly j) := by
  rw [V10B89a.frozenMoment_integral, integral_Icc_eq_integral_Ioc,
    ← intervalIntegral.integral_of_le (by norm_num : (-(1/4):ℝ) ≤ 1/4)]
  have h1 : (∫ y in (-(1/4):ℝ)..(1/4), expTaylor a y * V10B83a.trialRe j y) =
      ∫ y in (-(1/4):ℝ)..(1/4),
        (fun z => (taylorZ a * pilotPoly j).eval z) (2*y + 1/2) := by
    refine intervalIntegral.integral_congr (fun y _ => ?_)
    have hy : (2*y+1/2)/2 - 1/4 = y := by ring
    simp only [eval_mul, taylorZ_eval, V10B91a.pilot_trial, hy]
  rw [h1, intervalIntegral.integral_comp_mul_add
    (fun z => (taylorZ a * pilotPoly j).eval z) (by norm_num : (2:ℝ) ≠ 0)]
  have ha : (2:ℝ) * -(1/4) + 1/2 = 0 := by norm_num
  have hb : (2:ℝ) * (1/4) + 1/2 = 1 := by norm_num
  rw [ha, hb, V10B91a.poly_interval, V10B95a.antideriv_difference, smul_eq_mul]
  ring

theorem moment_value (t : Tables) (ht : TableFacts t) (j : Fin 16)
    (q s e : List ℤ) (a : ℝ) (hj : columnOK j.val q s = true)
    (he : P e = Polynomial.C (expScale:ℝ) * taylorZ a) (hel : e.length = 8) :
    ((dotL q (contractL e t.mom1 160) : ℤ) : ℝ) =
      2 * (expScale:ℝ) * (t.L:ℝ) * frozenMoment j a := by
  obtain ⟨hPq, _, hlq, _, _⟩ := column_facts j q s hj
  rw [← hlq, V10B95a.contract_value e q t.mom1 (fun k => 1/((k:ℝ)+1)) (t.L:ℝ)
    (by rw [ht.l1]; omega) ht.h1, he, hPq, mul_assoc, V10B95a.Jw_C_mul,
    frozenMoment_Jw]
  ring

theorem gram_value (t : Tables) (ht : TableFacts t) (i j : Fin 16)
    (p r q s : List ℤ) (hi : columnOK i.val p r = true)
    (hj : columnOK j.val q s = true) :
    ((dotL q (contractL p t.mom1 160) : ℤ) : ℝ) =
      (t.L:ℝ) * Jw (fun k => 1/((k:ℝ)+1)) (pilotPoly i * pilotPoly j) := by
  obtain ⟨hPp, _, hlp, _, _⟩ := column_facts i p r hi
  obtain ⟨hPq, _, hlq, _, _⟩ := column_facts j q s hj
  rw [← hlq, V10B95a.contract_value p q t.mom1 (fun k => 1/((k:ℝ)+1)) (t.L:ℝ)
    (by rw [ht.l1]; omega) ht.h1, hPp, hPq]

/-! The certified entry. -/

def closeOK (a E S L D rowv m1 m2 m3 m4 g : ℤ) : Bool :=
  decide ((E^2 * rowv + S * (m1 * m2 + m3 * m4)) * 2^40 -
        a * (4 * S * L^2 * E^2 * D^2) ≤ 2^10 * (4 * S * L^2 * E^2 * D^2)) &&
  decide (-(2^10 * (4 * S * L^2 * E^2 * D^2)) ≤
      (E^2 * rowv + S * (m1 * m2 + m3 * m4)) * 2^40 -
        a * (4 * S * L^2 * E^2 * D^2)) &&
  decide (g ≤ 2 * (L * D^2)) && decide (-(2 * (L * D^2)) ≤ g)

def entryError : ℝ := 1/2^24 + (1/8192 + 1/50000) + 1/2^30

theorem entry_certificate (t : Tables) (ht : TableFacts t) (i j : Fin 16)
    (p r q s : List ℤ) (a : ℤ) (hi : columnOK i.val p r = true)
    (hj : columnOK j.val q s = true)
    (h : closeOK a expScale t.S t.L (denom:ℤ)
      (entryL t.S t.L (rowW t.sc t.sh t.T t.mom1 p r)
        (contractL p t.mom2 160) (contractL r t.mom2 160) q s)
      (dotL p (contractL expMinus t.mom1 160))
      (dotL q (contractL expPlus t.mom1 160))
      (dotL p (contractL expPlus t.mom1 160))
      (dotL q (contractL expMinus t.mom1 160))
      (dotL q (contractL p t.mom1 160)) = true) :
    ‖inner ℂ (V10B78a.archPole (dividedTrial i)) (dividedTrial j) -
        ((((a:ℝ)/2^40 : ℝ)) : ℂ)‖ ≤ entryError := by
  have hrow := closed_row t ht i j p r q s hi hj
  have hmi := moment_value t ht i p r expMinus (-1/2) hi expMinus_value rfl
  have hpj := moment_value t ht j q s expPlus (1/2) hj expPlus_value rfl
  have hpi := moment_value t ht i p r expPlus (1/2) hi expPlus_value rfl
  have hmj := moment_value t ht j q s expMinus (-1/2) hj expMinus_value rfl
  have hg := gram_value t ht i j p r q s hi hj
  simp only [closeOK, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  have h1' := (Int.cast_le (R := ℝ)).mpr h1
  have h2' := (Int.cast_le (R := ℝ)).mpr h2
  have h3' := (Int.cast_le (R := ℝ)).mpr h3
  have h4' := (Int.cast_le (R := ℝ)).mpr h4
  simp only [Int.cast_sub, Int.cast_add, Int.cast_mul, Int.cast_pow, Int.cast_neg,
    Int.cast_ofNat, Int.cast_natCast] at h1' h2' h3' h4'
  rw [hrow, hmi, hpj, hpi, hmj] at h1' h2'
  rw [hg] at h3' h4'
  have hD : (0:ℝ) < (denom:ℝ) := Nat.cast_pos.mpr V10B45a.denom_pos
  have hS := ht.hS
  have hL := ht.hL
  have hE : (0:ℝ) < (expScale:ℝ) := by norm_num [expScale]
  set J : ℝ := Jw (fun k => 1/((k:ℝ)+1)) (pilotPoly i * pilotPoly j) with hJ
  set d : ℝ := archConst - (-(17219455:ℝ)/10000000) with hd
  set M : ℝ := frozenMoment i (-1/2) * frozenMoment j (1/2) +
    frozenMoment i (1/2) * frozenMoment j (-1/2) with hM
  set X0 : ℝ := closedExact i j with hX
  set D : ℝ := (denom:ℝ) with hDdef
  have hD0 : D ≠ 0 := hD.ne'
  set Q : ℝ := 4 * (t.S:ℝ) * (t.L:ℝ)^2 * (expScale:ℝ)^2 * D^2 with hQ
  have hQpos : 0 < Q := by rw [hQ]; positivity
  set V : ℝ := (X0 - d * ((1/2) * J) + M) / D^2 with hV
  have hnum : ((expScale:ℝ)^2 * (4 * (t.S:ℝ) * (t.L:ℝ)^2 * (X0 - d * ((1/2) * J))) +
      (t.S:ℝ) * (2 * (expScale:ℝ) * (t.L:ℝ) * frozenMoment i (-1/2) *
          (2 * (expScale:ℝ) * (t.L:ℝ) * frozenMoment j (1/2)) +
        2 * (expScale:ℝ) * (t.L:ℝ) * frozenMoment i (1/2) *
          (2 * (expScale:ℝ) * (t.L:ℝ) * frozenMoment j (-1/2)))) = Q * V := by
    rw [hQ, hV, hM]
    field_simp
    ring
  rw [hnum] at h1' h2'
  have hVa : |V - (a:ℝ)/2^40| ≤ 1/2^30 := by
    rw [abs_le]
    constructor
    · have h5 : (a:ℝ) * Q - 2^10 * Q ≤ V * 2^40 * Q := by nlinarith [h2']
      have h6 : (a:ℝ) - 2^10 ≤ V * 2^40 := by
        apply le_of_mul_le_mul_right _ hQpos
        linarith [h5, sub_mul (a:ℝ) (2^10) Q]
      linarith [h6]
    · have h5 : V * 2^40 * Q ≤ (a:ℝ) * Q + 2^10 * Q := by nlinarith [h1']
      have h6 : V * 2^40 ≤ (a:ℝ) + 2^10 := by
        apply le_of_mul_le_mul_right _ hQpos
        linarith [h5, add_mul (a:ℝ) (2^10) Q]
      linarith [h6]
  have hGram : |J| ≤ 2 * D^2 := by
    rw [abs_le]
    constructor
    · apply le_of_mul_le_mul_left _ hL
      linarith [h4']
    · apply le_of_mul_le_mul_left _ hL
      linarith [h3']
  have hmat : matrixValue i j - V = d * (J / D^2) / 2 := by
    unfold V10B91a.matrixValue V10B85a.denomR
    rw [← hDdef, ← hM, ← hX, hV]
    field_simp
    ring
  have hdb : |d| ≤ 1/8192 + 1/50000 := V10B93a.arch_const_bound
  have hmv : |matrixValue i j - V| ≤ 1/8192 + 1/50000 := by
    have hq : |J / D^2| ≤ 2 := by
      rw [abs_div, abs_of_pos (pow_pos hD 2), div_le_iff₀ (pow_pos hD 2)]
      exact hGram
    rw [hmat, abs_div, abs_mul, abs_two]
    have := mul_le_mul hdb hq (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 1/8192 + 1/50000)
    have h7 := div_le_div_of_nonneg_right this (by norm_num : (0:ℝ) ≤ 2)
    have h8 : (1/8192 + 1/50000 : ℝ) * 2 / 2 = 1/8192 + 1/50000 := by ring
    exact h7.trans_eq h8
  have htot : |matrixValue i j - (a:ℝ)/2^40| ≤ (1/8192 + 1/50000) + 1/2^30 :=
    (abs_sub_le _ V _).trans (add_le_add hmv hVa)
  have htotC : ‖(matrixValue i j : ℂ) - (((a:ℝ)/2^40 : ℝ) : ℂ)‖ ≤
      (1/8192 + 1/50000) + 1/2^30 := by
    rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
    exact htot
  refine (norm_sub_le_norm_sub_add_norm_sub _ (matrixValue i j : ℂ) _).trans ?_
  unfold entryError
  rw [add_assoc]
  exact add_le_add (V10B91a.entry_matrix_difference i j) htotC

end

end WeilDefect.MasterRecon.V10B96a

#print axioms WeilDefect.MasterRecon.V10B96a.legF_step
#print axioms WeilDefect.MasterRecon.V10B96a.goL_getD
#print axioms WeilDefect.MasterRecon.V10B96a.goL_length
#print axioms WeilDefect.MasterRecon.V10B96a.legL_value
#print axioms WeilDefect.MasterRecon.V10B96a.comb_value
#print axioms WeilDefect.MasterRecon.V10B96a.row_substitution
#print axioms WeilDefect.MasterRecon.V10B96a.pilot_value
#print axioms WeilDefect.MasterRecon.V10B96a.harmonic_table
#print axioms WeilDefect.MasterRecon.V10B96a.checkDiv_value
#print axioms WeilDefect.MasterRecon.V10B96a.moment_table
#print axioms WeilDefect.MasterRecon.V10B96a.term_zero
#print axioms WeilDefect.MasterRecon.V10B96a.term_step
#print axioms WeilDefect.MasterRecon.V10B96a.chain_value
#print axioms WeilDefect.MasterRecon.V10B96a.checkKern_value
#print axioms WeilDefect.MasterRecon.V10B96a.q_data
#print axioms WeilDefect.MasterRecon.V10B96a.q_coeff
#print axioms WeilDefect.MasterRecon.V10B96a.kernel_table
#print axioms WeilDefect.MasterRecon.V10B96a.action_value
#print axioms WeilDefect.MasterRecon.V10B96a.length_addL
#print axioms WeilDefect.MasterRecon.V10B96a.length_negL
#print axioms WeilDefect.MasterRecon.V10B96a.length_compL
#print axioms WeilDefect.MasterRecon.V10B96a.length_kernL
#print axioms WeilDefect.MasterRecon.V10B96a.length_actionL
#print axioms WeilDefect.MasterRecon.V10B96a.dotL_comm
#print axioms WeilDefect.MasterRecon.V10B96a.tables_facts
#print axioms WeilDefect.MasterRecon.V10B96a.column_facts
#print axioms WeilDefect.MasterRecon.V10B96a.closed_row
#print axioms WeilDefect.MasterRecon.V10B96a.expPlus_value
#print axioms WeilDefect.MasterRecon.V10B96a.expMinus_value
#print axioms WeilDefect.MasterRecon.V10B96a.taylorZ_eval
#print axioms WeilDefect.MasterRecon.V10B96a.frozenMoment_Jw
#print axioms WeilDefect.MasterRecon.V10B96a.moment_value
#print axioms WeilDefect.MasterRecon.V10B96a.gram_value
#print axioms WeilDefect.MasterRecon.V10B96a.entry_certificate
