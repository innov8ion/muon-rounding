module

public import MuonRounding.Lemmas.Bounds

public section

namespace MuonRounding

set_option maxRecDepth 12000
set_option maxHeartbeats 3000000

/-- Take the candidate directly from the exact recurrence. Both option equalities
are required, so the fallback value cannot hide a failed computation. -/
private theorem control (X : Block)
    (h : let E := (five some true X).getD 0
         five some true X = some E ∧ five some false X = some E ∧ accepts E (9/4)) :
    ∃ E, five some true X = some E ∧ five some false X = some E ∧
      ∀ u v : ℝ, energy E u v ≤ (3/2:ℝ)^2 * (u^2 + v^2) := by
  refine ⟨_, h.1, h.2.1, ?_⟩
  intro u v
  have bound := gram_bound _ _ h.2.2 u v
  rw [show (3/2:ℝ)^2 = ((9/4:ℚ) : ℝ) by norm_num]
  exact bound

/-- Upper bound from the Gram test, lower bound from the direction (1,t). -/
private theorem attained (Y : Block) (r : ℝ) (L : ℚ) (t : ℝ)
    (ok : accepts Y L) (pos : 0 ≤ r) (sq : (L : ℝ) = r^2)
    (eq : energy Y 1 t = r^2 * (1^2 + t^2)) : hasNorm Y r := by
  refine ⟨pos, ?_, 1, t, ?_, eq⟩
  · rw [← sq]
    exact gram_bound Y L ok
  · linarith [sq_nonneg t]

/-- The reference order alone has a large norm on this input. -/
theorem reference_case :
    witness !![5/16, 5/8; 5/8, 5/16] 131 (135/128) := by
  refine ⟨⟨?_, 16579442, ?_⟩, control _ ?_,
    ⟨!![65,66;66,65], ?_, ?_⟩, ⟨!![5/128,65/64;65/64,5/128], ?_, ?_⟩⟩
  · decide +kernel
  · decide +kernel
  · unfold accepts
    decide +kernel
  · decide +kernel
  · apply attained _ _ (131^2) 1
    · unfold accepts
      decide +kernel
    all_goals norm_num [energy]
  · decide +kernel
  · apply attained _ _ ((135/128)^2) 1
    · unfold accepts
      decide +kernel
    all_goals norm_num [energy]

/-- Regrouping reverses the outcome on the second input. -/
theorem regrouped_case :
    witness !![133/512, 167/256; 167/256, 133/512] (289/256) 7766016 := by
  refine ⟨⟨?_, 16659878, ?_⟩, control _ ?_,
    ⟨!![5/256,71/64;71/64,5/256], ?_, ?_⟩,
    ⟨!![-3883008,3883008;3883008,-3883008], ?_, ?_⟩⟩
  · decide +kernel
  · decide +kernel
  · unfold accepts
    decide +kernel
  · decide +kernel
  · apply attained _ _ ((289/256)^2) 1
    · unfold accepts
      decide +kernel
    all_goals norm_num [energy]
  · decide +kernel
  · apply attained _ _ (7766016^2) (-1)
    · unfold accepts
      decide +kernel
    all_goals norm_num [energy]

/-- Neither parenthesization protects this one input. -/
theorem shared_case :
    witness !![138/512, 330/512; 330/512, 138/512] 8224768 7766016 := by
  refine ⟨⟨?_, 16575815, ?_⟩, control _ ?_,
    ⟨!![-4112384,4112384;4112384,-4112384], ?_, ?_⟩,
    ⟨!![-3883008,3883008;3883008,-3883008], ?_, ?_⟩⟩
  · decide +kernel
  · decide +kernel
  · unfold accepts
    decide +kernel
  · decide +kernel
  · apply attained _ _ (8224768^2) (-1)
    · unfold accepts
      decide +kernel
    all_goals norm_num [energy]
  · decide +kernel
  · apply attained _ _ (7766016^2) (-1)
    · unfold accepts
      decide +kernel
    all_goals norm_num [energy]

end MuonRounding
