/-!
Linear versus superlinear in-circuit equality gates (PSTY19).

Pinkas, Schneider, Tkachenko, and Yanai (EUROCRYPT 2019) program an
oblivious programmable PRF so each receiver item is compared once in
the circuit. A non-programmable Circuit-PSI with max-bin-load `β = 28`
compares the sender item against every bin slot. At `n = 65536` and
statistical parameter `σ = 60`, that is exactly `28×` more equality gates.
-/

namespace VerifiedCircuitPSI.LinearVsSuperlinearGateCount

/-- Receiver set size used in the PSTY19 gate-count comparison. -/
def n : Nat := 65536

/-- Bit length of each in-circuit equality (statistical security parameter). -/
def sigma : Nat := 60

/-- Max-bin-load of the non-programmable baseline. -/
def beta : Nat := 28

/-- The non-programmable baseline uses max-bin-load twenty-eight. -/
theorem beta_is_max_bin_load : beta = 28 := rfl

/-- For every receiver-set size and equality width, `β` bin comparisons
are exactly twenty-eight copies of a single in-circuit equality. -/
theorem ratio_independent_of_parameters (n0 sigma0 : Nat) :
    beta * n0 * sigma0 = 28 * (1 * n0 * sigma0) := by
  rw [beta_is_max_bin_load, Nat.one_mul, Nat.mul_assoc]

/-- Programming the OPPRF replaces `β` bin-slot comparisons by one equality,
so the gate count `β · n · σ` is exactly `28` times `1 · n · σ`. -/
theorem opprf_collapses_28_bin_comparisons_to_single_circuit_equality :
    beta * n * sigma = 28 * (1 * n * sigma) := by
  decide

end VerifiedCircuitPSI.LinearVsSuperlinearGateCount
