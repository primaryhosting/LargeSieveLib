# AXIOM-COMPAT — cross-check against the real public AxiomMath/PrimeGapsLib

**Date of check:** 2026-08-18
**Method:** shallow clone of the public repository; every claim below read
directly from source at the pinned commit (not from the audit document).

## Upstream identity

- **Repository:** https://github.com/AxiomMath/PrimeGapsLib
  ("Public Lean library for formalizations related to prime gaps, maintained
  by Axiom Math"; repo description: "Lean formalization of bounded gaps
  between primes"; created/pushed 2026-08-18)
- **Commit verified against:**
  `1faa7b14e82ddebc2772dfb9153922f01b106477`
  (2026-08-18 11:28:40 -0700, "feat(formalization.yaml): more details (#6)")
- **License:** Apache-2.0 — CONFIRMED (root `LICENSE` is the Apache 2.0 text;
  `formalization.yaml` declares `license: "Apache-2.0"`). Our Apache-2.0
  positioning stands.
- **Status:** upstream is **sorry-free** (`formalization.yaml`:
  `sorry_count: 0`, axioms `[propext, Classical.choice, Quot.sound]`). The
  flagship result — BV implies gaps ≤ 246 infinitely often — is fully proved
  *conditional on* `BombieriVinogradov`. Proofs generated collaboratively by
  Axiom Math human formalisers and **AxiomProver** (their in-house system).
- **Dependency note:** upstream requires Mathlib **and** an Axiom fork of
  PrimeNumberTheoremAnd (`AxiomMath/PrimeNumberTheoremAnd`, rev
  `2667e414c38e`). Their Comparator challenge file, however, is
  **Mathlib-only** — which is exactly the surface our future bridge targets.

## (a) Their `BombieriVinogradov : Prop` — verbatim

From `Challenge/Basic.lean` (identical definition in
`PrimeGapsTheory/NumberTheory/BombieriVinogradov.lean`), at commit
`1faa7b14e82d`:

```lean
-- Corresponds to (1.3) in James Maynard's paper *Small gaps between primes*.
def BombieriVinogradov : Prop := ∀ θ < (1 / 2 : ℝ), ∀ A ≥ (1 : ℝ), ∃ c > (0 : ℝ), ∀ x ≥ (3 : ℝ),
    ∑ q ∈ Icc (1 : ℕ) ⌊x ^ θ⌋₊, ⨆ a : (ZMod q)ˣ, |(π(x; q, a) - π(x) / φ q : ℝ)| ≤ c * x / x.log ^ A
```

where `π(x; q, a)` is their `Real.primeCountingZMod x q a`
(`{p : ℕ | p.Prime ∧ (p : ZMod q) = a ∧ p ≤ x}.ncard`) and
`π(x)` is `⌊x⌋₊.primeCounting`.

**Verdict:** matches the audit's "rough mathematical shape" (sum over
`q ≤ x^θ`, sup over reduced residues, `≤ c·x/(log x)^A`, `θ < 1/2`) — the
audit's `max_{(a,q)=1}` is realised upstream as `⨆ a : (ZMod q)ˣ`. Our
README/docs describe the lane accurately (classical single-prime BV, not
prime-pair Hardy–Littlewood) and correctly commit to targeting **their exact
Prop**, never a lookalike.

## (b) Comparator config schema

Upstream keeps two configs in a `Comparator/` directory.
`Comparator/comparator.json` at the verified commit:

```json
{
    "challenge_module": "Challenge.Basic",
    "solution_module": "Solution.Basic",
    "theorem_names": [
        "bombieriVinogradov_implies_prime_gap_le_246",
        "bombieriVinogradov_implies_nth_prime_gap_le_246"
    ],
    "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"],
    "enable_nanoda": true
}
```

(`Comparator/comparator_fast.json` has the same five fields for the
fast challenge: gap ≤ 600 and certificate-conditional 246 variants.)

**Verdict:** the audit's schema
(`challenge_module`/`solution_module`/`theorem_names`/`permitted_axioms`/
`enable_nanoda`) is CONFIRMED field-for-field. Our `comparator.json` already
uses exactly this shape — no schema fix needed. Invocation detail the audit
did not state: upstream runs `lake env comparator Comparator/comparator.json`
(the `comparator` tool from https://github.com/leanprover/comparator; Linux
only; full config "can take hours"). Our CI previously invoked
`comparator --config comparator.json`; fixed to
`lake env comparator comparator.json`.

## (c) Toolchain matrix

| | LargeSieveLib (this repo) | AxiomMath/PrimeGapsLib @ `1faa7b1` |
|---|---|---|
| Lean | `leanprover/lean4:v4.32.0` | `leanprover/lean4:v4.33.0-rc1` |
| Mathlib | `v4.32.0` tag | rev `288f16d9a07189233a9bc5e1c143c38d1f3f4d37` |
| Other deps | none | `AxiomMath/PrimeNumberTheoremAnd` @ `2667e414c38e` (challenge file itself is Mathlib-only) |
| Module system | classic imports | **Lean module system** (`module`, `public import`, `@[expose] public section`) |

**Verdict:** the audit's "newer 4.33 release candidate" is CONFIRMED and now
pinned exactly (`v4.33.0-rc1`). Docs updated (`lakefile.toml` comment,
`formalization.yaml`, `docs/ROADMAP.md` adapter-lane section). The
module-system requirement is a **new finding not in the audit**: a future
adapter branch must adopt module-system syntax, not merely bump versions.

## (d) Permitted axioms

Upstream: `["propext", "Quot.sound", "Classical.choice"]`.
Ours (`comparator.json`): `["propext", "Quot.sound", "Classical.choice"]`.
**Verdict:** exact match, including order. No change needed.

## (e) License

Apache-2.0 CONFIRMED (see above). Our repo's LICENSE/positioning is
compatible as planned.

## Adapter-branch plan (recorded; out of scope for v0.2)

1. Branch `axiom-compat` off trunk; bump `lean-toolchain` to
   `leanprover/lean4:v4.33.0-rc1` and Mathlib to rev `288f16d9a07189...`
   (their exact pins at the verified commit; re-pin whenever upstream moves).
2. Port our `Statement`/`LargeSieveLib` files to the Lean module system as
   required by that toolchain generation.
3. Far future — only after classical BV is actually proved on top of the
   large sieve: discharge their exact `BombieriVinogradov : Prop` as stated
   in `Challenge/Basic.lean`. Because that file is Mathlib-only, the bridge
   does not need their PNT+ fork.
4. Trunk never claims the adapter's toolchain; the adapter never claims
   trunk's proofs.

## Discrepancies between the audit (docs/AUDIT-2026-08-18.md) and upstream reality

1. **No factual errors found** in the audit's Axiom-facing claims: BV-Prop
   shape, hypothesis-carrying architecture, Comparator schema, "4.33 RC"
   toolchain, and Apache-2.0 license are all accurate at commit `1faa7b1`.
2. **Under-specified in the audit, now pinned:** exact toolchain
   (`v4.33.0-rc1`), exact Mathlib rev, exact commit hash, the `Comparator/`
   directory layout with a second `comparator_fast.json`, and the
   `lake env comparator <config>` invocation.
3. **Not mentioned by the audit:** upstream uses the Lean module system;
   upstream depends on an Axiom fork of PrimeNumberTheoremAnd (challenge
   file excepted); upstream is already sorry-free with the 246 result proved
   conditional on BV (audit's framing "derives the gap-246 result from it"
   is consistent but predates/omits the sorry-free confirmation); proof
   provenance is AxiomProver + human formalisers per their
   `formalization.yaml` (schema v0.4, mathlib-initiative).
4. **Naming nuance:** the audit calls the tool the "Lean Comparator"; the
   upstream README points at `leanprover/comparator` — same thing,
   confirmed real.

## Search trail (for reproducibility)

`gh search repos "PrimeGapsLib"` → single hit `AxiomMath/PrimeGapsLib`
(public, pushed 2026-08-18). Shallow clone (`--depth 1`) taken into a
scratchpad; all quotes above are from that working copy at
`1faa7b14e82ddebc2772dfb9153922f01b106477`.
