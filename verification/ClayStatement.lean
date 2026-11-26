import Mathlib.NumberTheory.LSeries.RiemannZeta

/-! E. Bombieri, “Problems of the Millennium: the Riemann Hypothesis”,
§ I, p. 1. https://www.claymath.org/wp-content/uploads/2022/05/riemann.pdf

“The nontrivial zeros of ζ(s) have real part equal to 1/2.”

At the pole, the classical meromorphic function has no zero to test.
The natural index starts at zero, so the excluded sequence starts at −2. -/
namespace ClayAudit

def Statement : Prop :=
  ∀ s : ℂ, s ≠ 1 → riemannZeta s = 0 →
    (∀ n : ℕ, s ≠ -2 * ((n : ℂ) + 1)) → s.re = (1 / 2 : ℝ)

theorem matchesMathlib : Statement ↔ RiemannHypothesis := by
  constructor
  · intro h s hz hn hp
    exact h s hp hz (fun n he => hn ⟨n, he⟩)
  · intro h s hp hz hn
    exact h s hz (fun ⟨n, he⟩ => hn n he) hp

end ClayAudit
