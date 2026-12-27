/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
public import Mathlib.NumberTheory.Real.GoldenRatio

import Mathlib.Analysis.SpecialFunctions.Gamma.Beta

/-!
# The Gamma function and the golden ratio

We prove that the golden ratio and its conjugate are the only solutions of `Γ (s - 1) = Γ (s + 1)`
at which the right-hand side does not have a pole.
-/

public section

open scoped goldenRatio

namespace Complex

/-- Away from the poles of `Γ (s + 1)`, the equation `Γ (s - 1) = Γ (s + 1)` holds exactly when `s`
is the golden ratio or its conjugate. The hypothesis `hs` is needed since `Complex.Gamma` takes the
value `0` at its poles, so both sides are `0` if `s` is a negative integer. -/
theorem Gamma_sub_one_eq_Gamma_add_one_iff {s : ℂ} (hs : ∀ m : ℕ, s ≠ -(m + 1)) :
    Gamma (s - 1) = Gamma (s + 1) ↔ s = φ ∨ s = ψ := by
  have h_add : (φ + ψ : ℂ) = 1 := mod_cast Real.goldenRatio_add_goldenConj
  have h_mul : (φ * ψ : ℂ) = -1 := mod_cast Real.goldenRatio_mul_goldenConj
  have h_quad : s = φ ∨ s = ψ ↔ s * (s - 1) = 1 := by grind
  rw [h_quad]
  rcases eq_or_ne s 0 with rfl | h0
  · simp [show Gamma (-1) = 0 by simpa using Gamma_neg_nat_eq_zero 1]
  rcases eq_or_ne s 1 with rfl | h1
  · norm_num
  have h : Gamma (s - 1) ≠ 0 := by
    refine Gamma_ne_zero fun m hm ↦ ?_
    match m with
    | 0 => grind
    | 1 => grind
    | m + 2 => grind [hs m]
  have h' : Gamma s = (s - 1) * Gamma (s - 1) := by
    simpa using Gamma_add_one (s - 1) (sub_ne_zero.2 h1)
  rw [Gamma_add_one s h0, h', ← mul_assoc, eq_comm, mul_eq_right₀ h]

end Complex
