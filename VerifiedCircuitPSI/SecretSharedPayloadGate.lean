import Mathlib.Tactic.Ring

/-!
Additive secret-shared payload output gate (PSTY19).

Pinkas, Schneider, Tkachenko, and Yanai (EUROCRYPT 2019) emit each
circuit-PSI payload as an additive share. One party holds a random mask;
the other holds the gated payload minus that mask. Adding the shares
reconstructs the payload on a match and zero on a miss.
-/

namespace VerifiedCircuitPSI.SecretSharedPayloadGate

/-- Second additive share: gated payload minus the first party's mask. -/
def share1 (mask payload : Int) (hit : Bool) : Int :=
  (if hit then payload else 0) - mask

/-- On a match, the second share is the payload minus the mask. -/
lemma share1_on_hit (mask payload : Int) :
    share1 mask payload true = payload - mask := by
  unfold share1
  simp

/-- On a miss, the second share is the negation of the mask. -/
lemma share1_on_miss (mask payload : Int) :
    share1 mask payload false = -mask := by
  unfold share1
  simp

/-- Adding the mask to `share1` cancels the mask and leaves the gated payload. -/
theorem additive_shares_reconstruct_exact_matched_payload_or_zero :
    ∀ (mask payload : Int) (hit : Bool),
      mask + share1 mask payload hit = (if hit then payload else 0) := by
  intros
  unfold share1
  ring

/-- A match reconstructs the payload exactly. -/
theorem reconstruct_matched_payload (mask payload : Int) :
    mask + share1 mask payload true = payload := by
  have h := additive_shares_reconstruct_exact_matched_payload_or_zero mask payload true
  simpa using h

/-- A miss reconstructs zero. -/
theorem reconstruct_miss_is_zero (mask payload : Int) :
    mask + share1 mask payload false = 0 := by
  have h := additive_shares_reconstruct_exact_matched_payload_or_zero mask payload false
  simpa using h

end VerifiedCircuitPSI.SecretSharedPayloadGate
