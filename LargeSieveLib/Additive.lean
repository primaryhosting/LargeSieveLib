/-
Copyright 2026 The LargeSieveLib contributors.
Released under Apache 2.0 license as described in the file LICENSE.

LargeSieveLib/Additive.lean — solution-side additive large sieve.

This module re-declares `LargeSieve.additive_large_sieve` (same fully
qualified name and statement as the trusted challenge in
Statement/LargeSieve.lean). It must NOT import Statement.LargeSieve;
Comparator builds challenge and solution environments separately and
compares the statements.

Assembly (v0.2 conservative constants, audit §2A fast repair):
  gallagher_sum:  ∑‖S_C(α)‖² ≤ δ⁻¹A + 2√A√B,  A = coeffMass (parseval_expSum),
  deriv bound:    B ≤ π²N²A,
  substitution:   δ⁻¹A + 2√A√B ≤ δ⁻¹A + 2πN·A = (2πN + δ⁻¹)·A.
The old `(πN + 1/δ)` headline did NOT follow from these lemmas (Blocker A).
-/
import Statement.Defs
import LargeSieveLib.Analytic

open scoped BigOperators

namespace LargeSieve

/-- **Additive large sieve** (v0.2 conservative constant) — solution side. -/
theorem additive_large_sieve
    (a : ℕ → ℂ) (M N : ℕ) (T : Finset ℝ) (δ : ℝ)
    (hδ : 0 < δ) (hδ1 : δ ≤ 1) (hT : IsSpaced T δ) :
    ∑ α ∈ T, ‖expSumC a M N α‖ ^ 2
      ≤ (2 * Real.pi * N + 1 / δ) * coeffMass a M N := by
  sorry

end LargeSieve
