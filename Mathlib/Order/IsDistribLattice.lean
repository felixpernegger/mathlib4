/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Order.ModularLattice

/-!
# Distributivity as a mixin

This file defines `IsDistribLattice`, a `Prop`-valued version of `DistribLattice`. It is meant for
lattices which are distributive only under additional hypotheses, such as the lattice of subgroups
of a group. To use the API of distributive lattices, obtain a `DistribLattice` instance from
`IsDistribLattice.toDistribLattice`.
-/

public section

variable {α β : Type*}

/-- A lattice is distributive if `⊔` distributes over `⊓`, or equivalently, `⊓` over `⊔`. This is a
`Prop`-valued version of `DistribLattice`. We only require an inequality because the other direction
holds in all lattices. -/
class IsDistribLattice (α : Type*) [Lattice α] : Prop where
  /-- `⊔` distributes over `⊓`. -/
  protected le_sup_inf (a b c : α) : (a ⊔ b) ⊓ (a ⊔ c) ≤ a ⊔ b ⊓ c

-- See note [reducible non-instances]
/-- Upgrade a lattice satisfying `IsDistribLattice` to a `DistribLattice`. -/
abbrev IsDistribLattice.toDistribLattice (α : Type*) [Lattice α] [IsDistribLattice α] :
    DistribLattice α where
  le_sup_inf := IsDistribLattice.le_sup_inf

-- See note [lower instance priority]
instance (priority := 100) DistribLattice.isDistribLattice [DistribLattice α] :
    IsDistribLattice α where
  le_sup_inf _ _ _ := le_sup_inf

variable [Lattice α] [Lattice β]

@[to_dual existing mk]
theorem IsDistribLattice.of_inf_sup_le (h : ∀ a b c : α, a ⊓ (b ⊔ c) ≤ a ⊓ b ⊔ a ⊓ c) :
    IsDistribLattice α :=
  @DistribLattice.isDistribLattice _ (.ofInfSupLe h)

@[to_dual]
theorem isDistribLattice_iff_inf_sup_left :
    IsDistribLattice α ↔ ∀ a b c : α, a ⊓ (b ⊔ c) = a ⊓ b ⊔ a ⊓ c :=
  ⟨fun _ ↦ let := IsDistribLattice.toDistribLattice α; inf_sup_left,
    fun h ↦ .of_inf_sup_le fun a b c ↦ (h a b c).le⟩

-- See note [lower instance priority]
instance (priority := 100) IsDistribLattice.isModularLattice [IsDistribLattice α] :
    IsModularLattice α :=
  let := IsDistribLattice.toDistribLattice α
  inferInstance

instance OrderDual.instIsDistribLattice [IsDistribLattice α] : IsDistribLattice αᵒᵈ :=
  let := IsDistribLattice.toDistribLattice α
  inferInstanceAs (IsDistribLattice αᵒᵈ)

@[simp]
theorem isDistribLattice_orderDual_iff : IsDistribLattice αᵒᵈ ↔ IsDistribLattice α :=
  ⟨fun _ ↦ inferInstanceAs (IsDistribLattice αᵒᵈᵒᵈ), fun _ ↦ inferInstance⟩

protected theorem Function.Injective.isDistribLattice [IsDistribLattice β] {f : α → β}
    (hf : f.Injective) (map_sup : ∀ a b, f (a ⊔ b) = f a ⊔ f b)
    (map_inf : ∀ a b, f (a ⊓ b) = f a ⊓ f b) : IsDistribLattice α := by
  let := IsDistribLattice.toDistribLattice β
  exact isDistribLattice_iff_inf_sup_left.mpr fun a b c ↦ hf <| by simp [*, inf_sup_left]

theorem OrderIso.isDistribLattice_iff (e : α ≃o β) : IsDistribLattice α ↔ IsDistribLattice β :=
  ⟨fun _ ↦ e.symm.injective.isDistribLattice e.symm.map_sup e.symm.map_inf,
    fun _ ↦ e.injective.isDistribLattice e.map_sup e.map_inf⟩
