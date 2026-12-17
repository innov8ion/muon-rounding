module

public import MuonRounding

public section

namespace MuonRounding

/-- The reference order alone has a large norm on this input. -/
theorem reference_failure :
    witness !![5/16, 5/8; 5/8, 5/16] 131 (135/128) := by
  exact reference_case

/-- Regrouping reverses the outcome on the second input. -/
theorem regrouped_failure :
    witness !![133/512, 167/256; 167/256, 133/512] (289/256) 7766016 := by
  exact regrouped_case

/-- Neither parenthesization protects this one input. -/
theorem shared_failure :
    witness !![138/512, 330/512; 330/512, 138/512] 8224768 7766016 := by
  exact shared_case

/-- For any rational block and exact Gram check, acceptance bounds
squared gain on every real vector. This does not ensure polar accuracy. -/
theorem guard_sound (Y : Block) (L : ℚ) (ok : accepts Y L) (u v : ℝ) :
    energy Y u v ≤ (L : ℝ) * (u^2 + v^2) := by
  exact gram_bound Y L ok u v

end MuonRounding
