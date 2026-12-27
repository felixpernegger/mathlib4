/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Order.Defs.Lattice

/-!
# Distributivity of a lattice

`IsDistribLattice` expresses distributivity as a property of an existing lattice.
-/

@[expose] public section

/-- An unbundled version of `DistribLattice`. -/
class IsDistribLattice (α : Type*) [Lattice α] : Prop where
  /-- The supremum distributes over the infimum. -/
  protected le_sup_inf (x y z : α) : (x ⊔ y) ⊓ (x ⊔ z) ≤ x ⊔ y ⊓ z

-- See note [lower instance priority]
instance (priority := 100) (α : Type*) [DistribLattice α] : IsDistribLattice α :=
  ⟨DistribLattice.le_sup_inf⟩

/-- Equip a lattice satisfying `IsDistribLattice` with its distributive lattice structure. -/
abbrev IsDistribLattice.toDistribLattice (α : Type*) [Lattice α] [IsDistribLattice α] :
    DistribLattice α where
  le_sup_inf := IsDistribLattice.le_sup_inf

/-- Prove distributivity of a lattice using the dual distributive law. -/
theorem IsDistribLattice.of_inf_sup_le {α : Type*} [Lattice α]
    (h : ∀ a b c : α, a ⊓ (b ⊔ c) ≤ a ⊓ b ⊔ a ⊓ c) : IsDistribLattice α :=
  letI := DistribLattice.ofInfSupLe h
  inferInstance
