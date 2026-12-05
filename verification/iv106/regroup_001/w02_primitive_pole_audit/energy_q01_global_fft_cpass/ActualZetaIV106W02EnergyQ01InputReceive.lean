import WeilDefect.Arithmetic.ActualZetaIV106W02EnergyQ01NeutralInput

namespace WeilDefect
noncomputable section
open Finset
open scoped BigOperators

-- Byte-level admission condition; no assumption of decoder success.
-- The original blob/base64/hash checks precede this modeled boundary.
def neutralIV106W02QIN_valid (qb zb : QBDRaw) : Prop :=
  qb.length=164920 ∧ zb.length=21280 ∧
  neutralIV106W02QBD_finite qb (qb.length/8) ∧
  neutralIV106W02QBD_finite zb (zb.length/8)

-- Preserve rejection by both decoders and the original shape guard.
def neutralIV106W02QIN_read (qb zb : QBDRaw) : Option QNAInputs :=
  match neutralIV106W02QBD_decode qb with
  | none => none
  | some q =>
    match neutralIV106W02QBD_decode zb with
    | none => none
    | some z => neutralIV106W02QNA_assemble q z

def neutralIV106W02QIN_value (b : QBDRaw) (i : ℕ) : ℝ :=
  neutralIV106W02QBV_finiteValue (neutralIV106W02QBD_wordAt b i)

def neutralIV106W02QIN_scale (n : ℤ) : ℝ :=
  (n:ℝ)/((2^1074:ℕ):ℝ)

theorem neutralIV106W02QIN_decoded_value (b : QBDRaw)
    (a : QBDSequence) (ha : neutralIV106W02QBD_decode b=some a)
    (i : ℕ) (hi : i<a.length) :
    neutralIV106W02QIN_scale (a.data i)=
      neutralIV106W02QIN_value b i := by
  exact ((neutralIV106W02QBD_decode_sound b a ha).2.2 i hi).2.2.2

-- Convert the exact integer completion into a physical negative sum.
theorem neutralIV106W02QIN_scale_neg_sum (v : ℕ → ℤ) (k : ℕ) :
    neutralIV106W02QIN_scale (-(∑ j ∈ range k,v j)) =
      -(∑ j ∈ range k,neutralIV106W02QIN_scale (v j)) := by
  unfold neutralIV106W02QIN_scale
  rw [← Finset.sum_div]
  push_cast
  rw [neg_div]

-- Separate the actual assembly relation from its physical ownership.
-- Each raw-owned coordinate is tied to an independent finite value,
-- not to a hypothetical predecoded real sequence.
def neutralIV106W02QIN_ownership (qb zb : QBDRaw)
    (a : QNAInputs) : Prop :=
  a.contrast.length=21280 ∧
  (∀ c : Fin 4, (a.channels c).length=665) ∧
  (∀ c : Fin 4, ∀ i<665,
    neutralIV106W02QIN_scale ((a.channels c).data i) =
      neutralIV106W02QIN_value zb (665*c.val+i)) ∧
  (∀ i<665, ∀ j<31,
    neutralIV106W02QIN_scale (a.contrast.data (32*i+j)) =
      neutralIV106W02QIN_value qb (31*i+j)) ∧
  (∀ i<665,
    neutralIV106W02QIN_scale (a.contrast.data (32*i+31)) =
      -(∑ j ∈ range 31,neutralIV106W02QIN_value qb (31*i+j))) ∧
  (∀ i<665, ∑ j ∈ range 32,
    neutralIV106W02QIN_scale (a.contrast.data (32*i+j))=0)

def neutralIV106W02QIN_receivers (a : QNAInputs) : Prop :=
  (∀ c : Fin 4, neutralIV106W02QIR_receiver 13 665
    (a.channels c).data) ∧
  neutralIV106W02QIR_receiver 18 21280 a.contrast.data

theorem neutralIV106W02QIN_five_receivers (a : QNAInputs) :
    neutralIV106W02QIN_receivers a := by
  constructor
  · intro c
    exact neutralIV106W02QIR_receiver8192 665 (a.channels c).data (by decide)
  · exact neutralIV106W02QIR_receiver262144 21280 a.contrast.data (by decide)

-- Terminal existence follows from byte length and finiteness, not from
-- any assumed correctness of decoding, assembly, or FFT execution.
theorem neutralIV106W02QIN_terminal (qb zb : QBDRaw)
    (hvalid : neutralIV106W02QIN_valid qb zb) :
    ∃ (q z : QBDSequence) (a : QNAInputs),
      neutralIV106W02QBD_decode qb=some q ∧
      neutralIV106W02QBD_decode zb=some z ∧
      q.length=20615 ∧ z.length=2660 ∧
      neutralIV106W02QNA_assemble q z=some a ∧
      neutralIV106W02QIN_read qb zb=some a ∧
      neutralIV106W02QNA_rows q a.contrast 665 ∧
      neutralIV106W02QIN_ownership qb zb a ∧
      neutralIV106W02QIN_receivers a := by
  obtain ⟨hqb,hzb,hqf,hzf⟩ := hvalid
  obtain ⟨q,hq⟩ := (neutralIV106W02QBD_decode_success qb).2
    ⟨by omega,hqf⟩
  obtain ⟨z,hz⟩ := (neutralIV106W02QBD_decode_success zb).2
    ⟨by omega,hzf⟩
  have hql := (neutralIV106W02QBD_decode_sound qb q hq).2.1
  have hzl := (neutralIV106W02QBD_decode_sound zb z hz).2.1
  have hqshape : q.length=665*31 := by omega
  have hzshape : z.length=2660 := by omega
  obtain ⟨a,ha,hrows,hflat,hchannels⟩ :=
    neutralIV106W02QNA_assemble_sound q z hqshape hzshape
  have hread : neutralIV106W02QIN_read qb zb=some a := by
    rw [neutralIV106W02QIN_read,hq,hz,ha]
  have hown : neutralIV106W02QIN_ownership qb zb a := by
    refine ⟨hflat,fun c => (hchannels c).1,?_,?_,?_,?_⟩
    · intro c i hi
      obtain ⟨hb,he⟩ := (hchannels c).2 i hi
      rw [he]
      exact neutralIV106W02QIN_decoded_value zb z hz _ hb
    · intro i hi j hj
      have he := hrows.2.1 i hi j hj
      rw [he]
      exact neutralIV106W02QIN_decoded_value qb q hq _ (by omega)
    · intro i hi
      rw [hrows.2.2 i hi,neutralIV106W02QIN_scale_neg_sum]
      congr 1
      apply Finset.sum_congr rfl
      intro j hj
      have hj' := Finset.mem_range.mp hj
      exact neutralIV106W02QIN_decoded_value qb q hq _ (by omega)
    · intro i hi
      exact neutralIV106W02QNA_physical_neutral q a.contrast 665 i hrows hi
  exact ⟨q,z,a,hq,hz,by omega,hzshape,ha,hread,hrows,hown,
    neutralIV106W02QIN_five_receivers a⟩

-- Conversely, a returned witness forces both finite decodes and the
-- exact source shape. No default or shortened sequence can pass.
theorem neutralIV106W02QIN_read_valid (qb zb : QBDRaw)
    (a : QNAInputs) (ha : neutralIV106W02QIN_read qb zb=some a) :
    neutralIV106W02QIN_valid qb zb := by
  cases hq : neutralIV106W02QBD_decode qb with
  | none => simp [neutralIV106W02QIN_read,hq] at ha
  | some q =>
    cases hz : neutralIV106W02QBD_decode zb with
    | none => simp [neutralIV106W02QIN_read,hq,hz] at ha
    | some z =>
      have hass : neutralIV106W02QNA_assemble q z=some a := by
        simpa only [neutralIV106W02QIN_read,hq,hz] using ha
      have hs : q.length=665*31 ∧ z.length=2660 := by
        by_contra hn
        have hbad : q.length≠665*31 ∨ z.length≠2660 := by
          by_cases h : q.length=665*31
          · exact Or.inr (fun hz' => hn ⟨h,hz'⟩)
          · exact Or.inl h
        have hf := (neutralIV106W02QNA_assemble_failure q z).2 hbad
        rw [hass] at hf
        contradiction
      have hqb := (neutralIV106W02QBD_decode_sound qb q hq).1
      have hzb := (neutralIV106W02QBD_decode_sound zb z hz).1
      exact ⟨by omega,by omega,
        ((neutralIV106W02QBD_decode_success qb).1 ⟨q,hq⟩).2,
        ((neutralIV106W02QBD_decode_success zb).1 ⟨z,hz⟩).2⟩

theorem neutralIV106W02QIN_read_success (qb zb : QBDRaw) :
    (∃ a, neutralIV106W02QIN_read qb zb=some a) ↔
      neutralIV106W02QIN_valid qb zb := by
  constructor
  · rintro ⟨a,ha⟩
    exact neutralIV106W02QIN_read_valid qb zb a ha
  · intro hv
    obtain ⟨q,z,a,hq,hz,hql,hzl,hass,hread,_⟩ :=
      neutralIV106W02QIN_terminal qb zb hv
    exact ⟨a,hread⟩

theorem neutralIV106W02QIN_read_failure (qb zb : QBDRaw) :
    neutralIV106W02QIN_read qb zb=none ↔
      ¬ neutralIV106W02QIN_valid qb zb := by
  rw [← neutralIV106W02QIN_read_success]
  cases h : neutralIV106W02QIN_read qb zb <;> simp

theorem neutralIV106W02QIN_read_sound (qb zb : QBDRaw)
    (a : QNAInputs) (ha : neutralIV106W02QIN_read qb zb=some a) :
    neutralIV106W02QIN_ownership qb zb a ∧
      neutralIV106W02QIN_receivers a := by
  obtain ⟨q,z,v,hq,hz,hql,hzl,hass,hread,hrows,hown,hrec⟩ :=
    neutralIV106W02QIN_terminal qb zb (neutralIV106W02QIN_read_valid qb zb a ha)
  have he : v=a := Option.some.inj (hread.symm.trans ha)
  subst v
  exact ⟨hown,hrec⟩

-- Explicitly connect the physical ownership predicate to the very
-- zero-padded complex inputs consumed by the admitted receiver.
theorem neutralIV106W02QIN_channel_physical (qb zb : QBDRaw)
    (a : QNAInputs) (ha : neutralIV106W02QIN_ownership qb zb a)
    (c : Fin 4) (i : ℕ) (hi : i<665) :
    neutralIV106W02QIR_physical (2^1074) 665 (a.channels c).data i =
      (neutralIV106W02QIN_value zb (665*c.val+i):ℂ) := by
  have he := ha.2.2.1 c i hi
  simp only [neutralIV106W02QIR_physical,if_pos hi]
  exact congrArg (fun x : ℝ => (x:ℂ)) he

theorem neutralIV106W02QIN_contrast_physical (qb zb : QBDRaw)
    (a : QNAInputs) (ha : neutralIV106W02QIN_ownership qb zb a)
    (i j : ℕ) (hi : i<665) (hj : j<31) :
    neutralIV106W02QIR_physical (2^1074) 21280 a.contrast.data (32*i+j) =
      (neutralIV106W02QIN_value qb (31*i+j):ℂ) := by
  have he := ha.2.2.2.1 i hi j hj
  simp only [neutralIV106W02QIR_physical,if_pos (show 32*i+j<21280 by omega)]
  exact congrArg (fun x : ℝ => (x:ℂ)) he

theorem neutralIV106W02QIN_last_physical (qb zb : QBDRaw)
    (a : QNAInputs) (ha : neutralIV106W02QIN_ownership qb zb a)
    (i : ℕ) (hi : i<665) :
    neutralIV106W02QIR_physical (2^1074) 21280 a.contrast.data (32*i+31) =
      ((-(∑ j ∈ range 31,neutralIV106W02QIN_value qb (31*i+j)):ℝ):ℂ) := by
  have he := ha.2.2.2.2.1 i hi
  simp only [neutralIV106W02QIR_physical,if_pos (show 32*i+31<21280 by omega)]
  exact congrArg (fun x : ℝ => (x:ℂ)) he

#print axioms neutralIV106W02QIN_decoded_value
#print axioms neutralIV106W02QIN_scale_neg_sum
#print axioms neutralIV106W02QIN_five_receivers
#print axioms neutralIV106W02QIN_terminal
#print axioms neutralIV106W02QIN_read_valid
#print axioms neutralIV106W02QIN_read_success
#print axioms neutralIV106W02QIN_read_failure
#print axioms neutralIV106W02QIN_read_sound
#print axioms neutralIV106W02QIN_channel_physical
#print axioms neutralIV106W02QIN_contrast_physical
#print axioms neutralIV106W02QIN_last_physical

end
end WeilDefect
