module

public import MuonRounding.Basic

public section
namespace MuonRounding

/-- An absolute Gram row-sum bound controls every real direction. -/
theorem gram_bound (Y : Block) (L : ℚ) (ok : accepts Y L) (u v : ℝ) :
    energy Y u v ≤ (L : ℝ) * (u^2 + v^2) := by
  -- Expand the column Gram matrix over the rationals first.
  simp only [accepts, Matrix.mul_apply, Fin.sum_univ_two, Matrix.transpose_apply] at ok
  have p : (Y 0 0 : ℝ) * Y 0 0 + Y 1 0 * (Y 1 0 : ℝ) +
      |(Y 0 0 : ℝ) * Y 0 1 + Y 1 0 * (Y 1 1 : ℝ)| ≤ L := by
    exact_mod_cast ok.1
  have q : (Y 0 1 : ℝ) * Y 0 1 + Y 1 1 * (Y 1 1 : ℝ) +
      |(Y 0 0 : ℝ) * Y 0 1 + Y 1 0 * (Y 1 1 : ℝ)| ≤ L := by
    rw [mul_comm (Y 0 0 : ℝ), mul_comm (Y 1 0 : ℝ)]
    exact_mod_cast ok.2
  -- Bound the signed cross term with two nonnegative squares.
  let r := (Y 0 0 : ℝ) * Y 0 1 + Y 1 0 * (Y 1 1 : ℝ)
  have h := mul_nonneg (sub_nonneg.mpr (le_abs_self r)) (sq_nonneg (u+v))
  have k := mul_nonneg (sub_nonneg.mpr (neg_le_abs r)) (sq_nonneg (u-v))
  unfold r at h k
  unfold energy
  linarith only [h, k, mul_le_mul_of_nonneg_right p (sq_nonneg u),
    mul_le_mul_of_nonneg_right q (sq_nonneg v)]

end MuonRounding
