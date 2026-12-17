module

public import MuonRounding.Basic

public section
namespace MuonRounding

/-- An absolute Gram row-sum bound controls every real direction. -/
theorem gram_bound (Y : Block) (L : ℚ) (ok : accepts Y L) (u v : ℝ) :
    energy Y u v ≤ (L : ℝ) * (u^2 + v^2) := by
  sorry

end MuonRounding
