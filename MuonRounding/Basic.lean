module

public import MuonRounding.Defs
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.NormNum

public section
namespace MuonRounding

/-- The guard accepts the identity at squared cap 25/16.
The three witness statements have no hypotheses. -/
theorem guard_nonvacuous : accepts !![1,0;0,1] (25/16) := by
  unfold accepts
  decide +kernel

end MuonRounding
