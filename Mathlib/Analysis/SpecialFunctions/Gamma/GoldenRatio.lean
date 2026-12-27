/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
public import Mathlib.NumberTheory.Real.GoldenRatio

/-!
# The Gamma function and the golden ratio

We solve `Γ(s - 1) = Γ(s + 1)` using the recurrence for the reciprocal Gamma function,
which holds even at the poles of Gamma.
-/

public section

namespace Complex

open scoped goldenRatio

/-- The solutions of `Γ(s - 1) = Γ(s + 1)` are the golden ratio, its conjugate, and the
negative integers, where both sides vanish by convention. -/
theorem Gamma_sub_one_eq_Gamma_add_one_iff (s : ℂ) :
    Gamma (s - 1) = Gamma (s + 1) ↔ s = φ ∨ s = ψ ∨ ∃ n : ℕ, s + 1 = -n := by
  have h : (s - 1) * s - 1 = (s - φ) * (s - ψ) := by
    calc
      _ = s ^ 2 - (↑(φ + ψ) : ℂ) * s + ↑(φ * ψ) := by simp; ring
      _ = _ := by push_cast; ring
  rw [← inv_inj, one_div_Gamma_eq_self_mul_one_div_Gamma_add_one, sub_add_cancel,
    one_div_Gamma_eq_self_mul_one_div_Gamma_add_one s, ← mul_assoc, ← sub_eq_zero,
    ← sub_one_mul, h, mul_eq_zero, mul_eq_zero, sub_eq_zero, sub_eq_zero, inv_eq_zero,
    Gamma_eq_zero_iff, or_assoc]

/-- Away from the poles of `Γ(s + 1)`, the equation `Γ(s - 1) = Γ(s + 1)` characterizes
the golden ratio and its conjugate. -/
theorem Gamma_sub_one_eq_Gamma_add_one_iff_of_ne_zero {s : ℂ} (hs : Gamma (s + 1) ≠ 0) :
    Gamma (s - 1) = Gamma (s + 1) ↔ s = φ ∨ s = ψ := by
  rw [Gamma_sub_one_eq_Gamma_add_one_iff, ← Gamma_eq_zero_iff, or_iff_left hs]

end Complex
