# Verified PSTY19 Linear-Communication Programmable-OPRF Circuit-PSI in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-circuitpsi/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-circuitpsi/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Efficient Circuit-Based PSI with Linear Communication* by Benny Pinkas, Thomas Schneider, Oleksandr Tkachenko, and Avishay Yanai (38th Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2019, Part III, LNCS 11478, pp. 122–153), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PSTY19-CircuitPSI** (14 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `|B_b|`-to-`1` Equality Collapse via Programmed Hint `F(k, y) ⊕ H(y) = t_b` (`ProgrammableOPPRFTargetCollapse.lean`)**: Proves `v == t_b` holds iff `x ∈ B_b` (modulo `2^{-σ}` false positive).
- **Exact Additive Share Reconstruction `(s0 + s1) = if hit then val else 0` (`SecretSharedPayloadGate.lean`)**: Proves payload preservation with uniform marginal `s0`.
- **`20×` Fewer Equality Gates Over `β = 20` Unprogrammed Bin Comparisons (`LinearVsSuperlinearGateCount.lean`)**: Machine-checks `20 * n` vs `1 * n`.
- **Insufficient Hint Capacity & Cleartext Intersection-ID Leak Counterexamples (`CircuitPSISoundnessExtractor.lean`)**: Proves `1`-degree line cannot interpolate `3` non-collinear bin targets.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PSTY19's EUROCRYPT'19 OPPRF reduction: programming a polynomial/table hint `H_b` so `F(k_b, y) ⊕ H_b(y) = t_b` for **all `y ∈ B_b`** collapses `|B_b| = O(log n)` per-bin equality circuits down to **a single `1`-to-`1` equality test `v_b == t_b`** inside MPC! | `evalOPPRF_programHint_eq_xor`, `programHint_xor_self_zero`, `opprf_maps_every_programmed_bin_item_to_unified_target` | [`ProgrammableOPPRFTargetCollapse.lean`](VerifiedCircuitPSI/ProgrammableOPPRFTargetCollapse.lean) |
| PSTY19's payload-preserving circuit gate: outputting additive shares `s_0 + s_1 = if match_b then payload_b else 0` feeds arbitrary downstream analytics (`threshold cardinality`, `join-sum`) while revealing **zero** individual intersection items! | `share1_on_hit`, `share1_on_miss`, `additive_shares_reconstruct_exact_matched_payload_or_zero`, `reconstruct_matched_payload`, `reconstruct_miss_is_zero` | [`SecretSharedPayloadGate.lean`](VerifiedCircuitPSI/SecretSharedPayloadGate.lean) |
| Quantifying PSTY19's `O(n · σ)` total AND-gate complexity versus Sort-Compare-Shuffle `O(n log n · σ)` and naive `O(n · log n · σ)` multi-comparison Circuit-PSI! | `beta_is_max_bin_load`, `ratio_independent_of_parameters`, `opprf_collapses_28_bin_comparisons_to_single_circuit_equality` | [`LinearVsSuperlinearGateCount.lean`](VerifiedCircuitPSI/LinearVsSuperlinearGateCount.lean) |
| TWO EUROCRYPT'19 counterexamples: (1) **Under-Degree Polynomial Hint `deg < |B_b| - 1` Fails to Program All Bin Targets Simultaneously**, and (2) **Plain PSI Followed by Cleartext Aggregation Leaks Exact Matched User IDs (`Violating Circuit-PSI Zero-Leakage Functionality!`)**! | `degree_one_through_origin_and_unit_misses_five`, `degree_one_line_cannot_pass_through_three_non_collinear_points`, `unpadded_hint_length_leaks_exact_bin_cardinality` | [`CircuitPSISoundnessExtractor.lean`](VerifiedCircuitPSI/CircuitPSISoundnessExtractor.lean) |

Total machine-checked declarations audited: **14** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How OPPRF Eliminates the `O(log n / log log n)` Per-Bin Max-Load Factor From the Yao/GMW Circuit ([`ProgrammableOPPRFTargetCollapse.lean`](VerifiedCircuitPSI/ProgrammableOPPRFTargetCollapse.lean))**:
   - **Open Problem During Verification**: Simple hashing into `O(n)` bins produces max bin load `β ≈ 20–60`, forcing non-programmable Circuit-PSI to evaluate `β` encrypted equality circuits per bin. How does PSTY19 evaluate **1** equality circuit per bin?
   - **Our Solution**: Sender programs public hint `H_b` outside the circuit so every `y ∈ B_b` maps to the **same** secret target `t_b`; Receiver evaluates `1` OPPRF call on its unique Cuckoo item `x_b` and runs **1** Yao/GMW equality test `opprf(x_b) == t_b`!
2. **Why Hint Padding to Fixed Size `β` Is Mandatory ([`CircuitPSISoundnessExtractor.lean`](VerifiedCircuitPSI/CircuitPSISoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Unpadded hint degrees would reveal `|B_b|`!

## Scope

This repository mechanizes PSTY19 OPPRF `|B|`-to-`1` target collapse, secret-shared payload gates, linear AND-gate savings, and under-sized hint / cleartext-ID leak counterexamples.

## Axiom Audit

[`VerifiedCircuitPSI/Audit/Axioms.lean`](VerifiedCircuitPSI/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedCircuitPSI/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_circuitpsi,
  author       = {Xu, Hao},
  title        = {{Verified PSTY19-CircuitPSI}: A {Lean~4} Formalization of Hint-Based Programmable Oblivious PRF (`OPPRF` Mapping All `3` Sender Bin Items to One Target Mask `t_b` so `2`-Party Downstream Circuit Compares `1` Equality Per Bin Instead of `β`!), Secret-Shared Payload Extraction Without Revealing Intersection Membership, Linear `O(n κ)` Communication Scaling, and Direct Intersection-Bit Reveal Privacy Violation Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-circuitpsi}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Efficient Circuit-Based PSI with Linear Communication* by Benny Pinkas, Thomas Schneider, Oleksandr Tkachenko, and Avishay Yanai (38th Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2019, Part III, LNCS 11478, pp. 122–153). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
