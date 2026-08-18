/-
Copyright 2026 The LargeSieveLib contributors.
Released under Apache 2.0 license as described in the file LICENSE.

LargeSieveLib/Multiplicative.lean — solution-side multiplicative large sieve.

Re-declares `LargeSieve.multiplicative_large_sieve` (same name/statement as
the trusted challenge). Must NOT import Statement.LargeSieve.

Assembly: A (additive, at Farey points via fareySet_isSpaced with δ = 1/Q²)
+ B (Farey transport: distZ_fraction_lower_bound, reducedFraction_injective,
sum_reducedFractions_eq_sum_fareySet) + C (character track:
primitiveCharSum_le) ⇒ multiplicative bound with constant 2πN + Q².
-/
import Statement.Defs
import LargeSieveLib.Additive
import LargeSieveLib.Farey
import LargeSieveLib.Character

open scoped BigOperators

namespace LargeSieve

/-- **Multiplicative large sieve** (v0.2 conservative constant) — solution
side. -/
open scoped Classical in
theorem multiplicative_large_sieve
    (a : ℕ → ℂ) (M N Q : ℕ) (hQ : 0 < Q) :
    ∑ q ∈ Finset.Icc 1 Q,
      ((q : ℝ) / (Nat.totient q : ℝ)) *
        ∑ χ ∈ Finset.univ.filter (fun χ : DirichletCharacter ℂ q => χ.IsPrimitive),
          ‖charSum a M N q χ‖ ^ 2
      ≤ (2 * Real.pi * N + (Q : ℝ) ^ 2) * coeffMass a M N := by
  sorry

end LargeSieve
