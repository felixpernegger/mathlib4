/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Order.Lattice

/-!
# Distributivity as a property of a lattice

Use `IsDistribLattice` to state that a given lattice is distributive.
Use `let := IsDistribLattice.toDistribLattice α` to access the `DistribLattice` API.
-/

@[expose] public section

/-- A Prop-valued version of `DistribLattice` for an existing lattice. -/
class IsDistribLattice (α : Type*) [Lattice α] : Prop where
  /-- The distributive inequality for sup over inf. -/
  protected le_sup_inf (x y z : α) : (x ⊔ y) ⊓ (x ⊔ z) ≤ x ⊔ y ⊓ z

variable {α : Type*}

instance (priority := 100) DistribLattice.isDistribLattice [DistribLattice α] :
    IsDistribLattice α :=
  ⟨DistribLattice.le_sup_inf⟩

/-- Equip a lattice satisfying `IsDistribLattice` with a `DistribLattice` structure. -/
abbrev IsDistribLattice.toDistribLattice (α : Type*) [Lattice α] [IsDistribLattice α] :
    DistribLattice α where
  le_sup_inf := IsDistribLattice.le_sup_inf

theorem IsDistribLattice.of_inf_sup_le [Lattice α]
    (h : ∀ a b c : α, a ⊓ (b ⊔ c) ≤ a ⊓ b ⊔ a ⊓ c) : IsDistribLattice α :=
  ⟨(DistribLattice.ofInfSupLe h).le_sup_inf⟩

instance OrderDual.instIsDistribLattice [Lattice α] [IsDistribLattice α] :
    IsDistribLattice αᵒᵈ :=
  IsDistribLattice.of_inf_sup_le fun _ _ _ ↦ IsDistribLattice.le_sup_inf _ _ _
