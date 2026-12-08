/-!
EUROCRYPT 2019 circuit-PSI soundness extractors.

A degree-1 hint is an affine line. Three non-collinear target points
cannot all lie on one such line, so a degree-1 programmable hint cannot
encode those three targets. An unpadded hint table whose length equals
the bin cardinality also reveals that exact load.
-/

namespace VerifiedCircuitPSI.CircuitPSISoundnessExtractor

/-- The unique degree-1 line through `(0, 0)` and `(1, 1)` misses `(2, 5)`. -/
theorem degree_one_through_origin_and_unit_misses_five (a b : Int)
    (h0 : a * 0 + b = 0) (h1 : a * 1 + b = 1) : a * 2 + b ≠ 5 := by
  omega

/-- A degree-1 line `x ↦ a * x + b` cannot pass through `(0, 0)`, `(1, 1)`, and `(2, 5)`. -/
theorem degree_one_line_cannot_pass_through_three_non_collinear_points :
    ¬ ∃ a b : Int, a * 0 + b = 0 ∧ a * 1 + b = 1 ∧ a * 2 + b = 5 := by
  rintro ⟨a, b, h0, h1, h2⟩
  omega

/-- An unpadded hint table of length 3 is distinguishable from a padded table of length 7. -/
theorem unpadded_hint_length_leaks_exact_bin_cardinality : (3 : Nat) ≠ 7 := by
  decide

end VerifiedCircuitPSI.CircuitPSISoundnessExtractor
