# LargeSieveLib v0.2 dependency graph

Verbatim from the third-party audit (docs/AUDIT-2026-08-18.md §6). Note the
analytic track below is the audit's *preferred* centered-arc plan (v0.3
target, recovering the `πN` constant); the v0.2 sources implement the
conservative arbitrary-point lane (`sobolev_pointwise` → `gallagher_sum`,
headline `2πN`). See README "Constant decision".

```text
A. Centered analytic track
  centered_sobolev_pointwise
        ↓
  gallagher_sum_centered
        ↓
  parseval_expSum
  centre_integral_and_periodic
  norm_expSumC
  deriv_expSumC_sq_integral_le
        ↓
  additive_large_sieve

B. Farey track
  distZ_fraction_lower_bound
  reducedFraction_injective
  fareySet_isSpaced
  sum_reducedFractions_eq_sum_fareySet

C. Character track
  [Mathlib] gaussSum_mulShift_of_isPrimitive
  [Mathlib] character orthogonality
  primitive_character_support_on_units
  norm_gaussSum_sq_of_isPrimitive
  charSum_eq_gaussSum_inv_mul_expSum
        ↓
  primitiveCharSum_le

A + B + C
        ↓
  multiplicative_large_sieve

Future, explicitly outside v0.2
  Vaughan identity
  Type I / Type II estimates
  Siegel–Walfisz small-modulus input
  dyadic decomposition
  classical Bombieri–Vinogradov
  adapter to Axiom PrimeGapsLib
```

## v0.2 as implemented (conservative lane)

```text
A'. Arbitrary-point analytic track (v0.2)
  sobolev_pointwise
        ↓
  gallagher_sum
        ↓
  parseval_expSum
  expSumC_periodic          (centre_integral_and_periodic, integer centre)
  norm_expSumC
  hasDerivAt_expSumC
  deriv_expSumC_sq_integral_le
        ↓
  additive_large_sieve      (headline 2πN + 1/δ)

B. Farey track (audit Blocker-D nodes added)
  distZ_fraction_lower_bound
  reducedFraction_injective
  farey_denominator_sets_pairwiseDisjoint
  sum_reducedFractions_eq_sum_fareySet
  fareySet_isSpaced

C. Character track — unchanged from above

A' + B + C  →  multiplicative_large_sieve   (headline 2πN + Q²)
```
