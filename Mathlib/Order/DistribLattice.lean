/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Order.ModularLattice

/-!
# Distributivity as a mixin

This file defines `IsDistribLattice α`, a `Prop`-valued mixin stating that a given lattice `α` is
distributive. It is useful to *state* that a lattice is distributive, for instance on one side of
an equivalence, which is not possible with the data-carrying class `DistribLattice`.

To develop the theory of distributive lattices, use `DistribLattice` instead. One can switch from
`IsDistribLattice` to `DistribLattice` using `IsDistribLattice.distribLattice`.

## Main definitions

* `IsDistribLattice`: Lattices where `(x ⊔ y) ⊓ (x ⊔ z) = x ⊔ (y ⊓ z)`. We only require an
  inequality because the other direction holds in all lattices.
* `IsDistribLattice.distribLattice`: The `DistribLattice` structure on a lattice satisfying
  `IsDistribLattice`.

## Main results

* `isDistribLattice_iff_inf_sup_le`: Distributivity is equivalent to the dual distributive law.
* `IsDistribLattice.isModularLattice`: Distributive lattices are modular.
-/

@[expose] public section

variable {α : Type*}

/-- A lattice is distributive if `⊔` distributes over `⊓`, or equivalently if `⊓` distributes over
`⊔`. This is the `Prop`-valued mixin version of `DistribLattice`. -/
class IsDistribLattice (α : Type*) [Lattice α] : Prop where
  /-- The supremum distributes over the infimum. Use `le_sup_inf` instead. -/
  protected le_sup_inf (x y z : α) : (x ⊔ y) ⊓ (x ⊔ z) ≤ x ⊔ y ⊓ z

-- See note [lower instance priority]
instance (priority := 100) DistribLattice.isDistribLattice [DistribLattice α] :
    IsDistribLattice α :=
  ⟨DistribLattice.le_sup_inf⟩

-- See note [reducible non-instances]
/-- A lattice satisfying `IsDistribLattice` is a `DistribLattice`. -/
abbrev IsDistribLattice.distribLattice (α : Type*) [Lattice α] [IsDistribLattice α] :
    DistribLattice α where
  le_sup_inf := IsDistribLattice.le_sup_inf

/-- A lattice is distributive if and only if it satisfies the dual distributive law. -/
theorem isDistribLattice_iff_inf_sup_le [Lattice α] :
    IsDistribLattice α ↔ ∀ x y z : α, x ⊓ (y ⊔ z) ≤ x ⊓ y ⊔ x ⊓ z where
  mp _ _ _ _ := let := IsDistribLattice.distribLattice α; inf_sup_le
  mpr h := let := DistribLattice.ofInfSupLe h; inferInstance

instance OrderDual.instIsDistribLattice [Lattice α] [IsDistribLattice α] : IsDistribLattice αᵒᵈ :=
  let := IsDistribLattice.distribLattice α
  inferInstance

-- See note [lower instance priority]
instance (priority := 100) IsDistribLattice.isModularLattice [Lattice α] [IsDistribLattice α] :
    IsModularLattice α :=
  let := IsDistribLattice.distribLattice α
  inferInstance
