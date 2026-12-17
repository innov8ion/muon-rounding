module

public import MuonRounding.Lemmas.Bounds

public section

namespace MuonRounding

/-- The reference order alone has a large norm on this input. -/
theorem reference_case :
    witness !![5/16, 5/8; 5/8, 5/16] 131 (135/128) := by
  sorry

/-- Regrouping reverses the outcome on the second input. -/
theorem regrouped_case :
    witness !![133/512, 167/256; 167/256, 133/512] (289/256) 7766016 := by
  sorry

/-- Neither parenthesization protects this one input. -/
theorem shared_case :
    witness !![138/512, 330/512; 330/512, 138/512] 8224768 7766016 := by
  sorry

end MuonRounding
