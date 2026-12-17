module

public import Mathlib.Data.Int.Log
public import Mathlib.Data.Rat.Floor
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Basic.Real.Basic

@[expose] public section

/-!
# Five Polar Express steps on two by two matrices

A finite arithmetic model for the polynomial in Amsel et al., motivated by
Wang, Brunswic and Sengupta (arXiv 2612.08388v1). Coefficients are fixed
binary32 values. We round between tensor operations, with exact dot products
inside a matrix multiplication. No assertion about compiled code is made.
-/

namespace MuonRounding

abbrev Block := Matrix (Fin 2) (Fin 2) ℚ

/-- Binary rounding to p significant bits, including the leading bit.
The lower neighbor wins a midpoint exactly when its index is even. -/
def nearest (p : ℕ) (x : ℚ) : ℚ :=
  if x = 0 then 0 else
  let s := (2 : ℚ) ^ (Int.log 2 |x| + 1 - (p : ℤ))
  let q := ⌊x / s⌋
  let f := x / s - q
  if f < 1/2 ∨ (f = 1/2 ∧ q % 2 = 0) then q*s else (q+1)*s

/-- Round to binary32 then bfloat16. -/
def bf (x : ℚ) := nearest 8 (nearest 24 x)

/-- A conservative subset of the common normal range, with zero.
The spare upper binade also allows carry on rounding. -/
def store (X : Block) : Option Block :=
  let ok := fun (x : ℚ) => x = 0 ∨ ((2:ℚ)^(-126:ℤ) ≤ |x| ∧ |x| < 2^127)
  if ok (X 0 0) ∧ ok (X 0 1) ∧ ok (X 1 0) ∧ ok (X 1 1)
  then some (X.map bf) else none

/-- First five triples of the ten-step fit, fixed as exact dyadics. -/
def coefficients : List (ℚ × ℚ × ℚ) := [
  (1079681/131072, -12141329/524288, 4372711/262144),
  (8561501/2097152, -6067161/2097152, 8812819/16777216),
  (16468297/4194304, -2993419/1048576, 8922161/16777216),
  (3458433/1048576, -5084633/2097152, 8159097/16777216),
  (9634471/4194304, -6864505/4194304, 209853/524288)]

/-- With before = true evaluate (cA)A, otherwise c(AA).
Use some for exact arithmetic or store for the rounded recurrence. -/
def step (save : Block → Option Block) (before : Bool) (X : Block)
    (abc : ℚ × ℚ × ℚ) : Option Block := do
  let A ← save (X * X.transpose)
  let c := abc.2.2
  let T ← if before then do
      let U ← save (c • A)
      save (U * A)
    else do
      let U ← save (A * A)
      save (c • U)
  let V ← save (abc.2.1 • A)
  let B ← save (V + T)
  let W ← save (abc.1 • X)
  let Z ← save (B * X)
  save (W + Z)

def five (save : Block → Option Block) (before : Bool) (X : Block) :=
  coefficients.foldlM (step save before) X

/-- In this restricted normalization case the raw input is already bfloat16.
The exact Frobenius norm lies strictly inside the binary32 rounding cell
centered at n/2^24 in (1/2,1), as tested by squared positive midpoints.
Round that center to bfloat16. Multiply by binary32(1.01) and add
binary32(1e-7), storing after each. Division by the resulting one is exact. -/
def fixedByNormalization (X : Block) : Prop :=
  store X = some X ∧
  ∃ n : ℕ, 2^23 < n ∧ n < 2^24 ∧
    let z := (n : ℚ) / 2^24
    let t := (X 0 0)^2 + (X 0 1)^2 + (X 1 0)^2 + (X 1 1)^2
    (z - 1/2^25)^2 < t ∧ t < (z + 1/2^25)^2 ∧
    bf (bf (bf z * (4236247/4194304)) + 14073749/140737488355328) = 1

/-- Squared Euclidean norm of the image of the real vector (u,v). -/
def energy (Y : Block) (u v : ℝ) : ℝ :=
  (Y 0 0 * u + Y 0 1 * v)^2 + (Y 1 0 * u + Y 1 1 * v)^2

/-- Operator norm r, expressed by an upper bound and a nonzero attaining vector. -/
def hasNorm (Y : Block) (r : ℝ) : Prop :=
  0 ≤ r ∧ (∀ u v : ℝ, energy Y u v ≤ r^2 * (u^2 + v^2)) ∧
  ∃ u v : ℝ, 0 < u^2 + v^2 ∧ energy Y u v = r^2 * (u^2 + v^2)

/-- The exact recurrence starts at the same normalized input.
Both rounded outputs must exist within the checked range. -/
def witness (X : Block) (r s : ℝ) : Prop :=
  fixedByNormalization X ∧
  (∃ E, five some true X = some E ∧ five some false X = some E ∧
    ∀ u v : ℝ, energy E u v ≤ (3/2:ℝ)^2 * (u^2 + v^2)) ∧
  (∃ Y, five store true X = some Y ∧ hasNorm Y r) ∧
  (∃ Z, five store false X = some Z ∧ hasNorm Z s)

/-- Each absolute row sum of YᵀY is bounded by L. -/
def accepts (Y : Block) (L : ℚ) : Prop :=
  let G := Y.transpose * Y
  G 0 0 + |G 0 1| ≤ L ∧ G 1 1 + |G 1 0| ≤ L

end MuonRounding
namespace MuonRounding

/-- The reference order alone has a large norm on this input. -/
theorem reference_failure :
    witness !![5/16, 5/8; 5/8, 5/16] 131 (135/128) := by
  sorry

/-- Regrouping reverses the outcome on the second input. -/
theorem regrouped_failure :
    witness !![133/512, 167/256; 167/256, 133/512] (289/256) 7766016 := by
  sorry

/-- Neither parenthesization protects this one input. -/
theorem shared_failure :
    witness !![138/512, 330/512; 330/512, 138/512] 8224768 7766016 := by
  sorry

/-- For any rational block and exact Gram check, acceptance bounds
squared gain on every real vector. This does not ensure polar accuracy. -/
theorem guard_sound (Y : Block) (L : ℚ) (ok : accepts Y L) (u v : ℝ) :
    energy Y u v ≤ (L : ℝ) * (u^2 + v^2) := by
  sorry

end MuonRounding
