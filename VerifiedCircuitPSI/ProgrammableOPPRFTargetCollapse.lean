/-!
Programmable OPPRF hint target collapse (PSTY19).

Pinkas, Schneider, Tkachenko, and Yanai (EUROCRYPT 2019) program an
oblivious programmable PRF so that every programmed bin item evaluates
to one unified target. The hint is the XOR of the PRF value and that
target; evaluation XORs the hint back off.
-/

namespace VerifiedCircuitPSI.ProgrammableOPPRFTargetCollapse

/-- Hint that programs `prfVal` to evaluate to `target`. -/
def programHint (prfVal target : Nat) : Nat := Nat.xor prfVal target

/-- OPPRF evaluation: XOR the programmed hint off the PRF value. -/
def evalOPPRF (prfVal hint : Nat) : Nat := Nat.xor prfVal hint

/-- Unfolding the hint and the evaluation yields the nested XOR `f ^^^ (f ^^^ t)`. -/
theorem evalOPPRF_programHint_eq_xor (f t : Nat) :
    evalOPPRF f (programHint f t) = (f ^^^ (f ^^^ t)) := rfl

/-- Reassociate, cancel the programmed PRF value, and leave `0 ^^^ t`. -/
theorem programHint_xor_self_zero (f t : Nat) :
    f ^^^ (f ^^^ t) = 0 ^^^ t := by
  simp only [← Nat.xor_assoc, Nat.xor_self]

/-- Every programmed bin item collapses to the unified target. -/
theorem opprf_maps_every_programmed_bin_item_to_unified_target :
    ∀ f t : Nat, evalOPPRF f (programHint f t) = t := by
  intros f t
  simp only [evalOPPRF, programHint]
  change (f ^^^ (f ^^^ t)) = t
  simp only [← Nat.xor_assoc, Nat.xor_self]
  exact Nat.zero_xor t

end VerifiedCircuitPSI.ProgrammableOPPRFTargetCollapse
