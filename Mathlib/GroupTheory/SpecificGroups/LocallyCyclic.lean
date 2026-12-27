/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.GroupTheory.Finiteness
public import Mathlib.GroupTheory.SpecificGroups.Cyclic.Subgroup
public import Mathlib.Order.IsDistribLattice

import Mathlib.Data.Nat.Factorization.Induction

/-!
# Locally cyclic groups

A group is *locally cyclic* if all its finitely generated subgroups are cyclic.

## Main results

* `isLocallyCyclic_iff_exists_mem_zpowers`: a group is locally cyclic if and only if any two
  elements are contained in a common cyclic subgroup.
* `isDistribLattice_subgroup_iff_isLocallyCyclic`: a group is locally cyclic if and only if its
  lattice of subgroups is distributive. This is due to Ore.

## References

* {cite "ore1938"}[O. Ore, _Structures and group theory. II_]
-/

public section

open Subgroup

variable {G G' : Type*} [Group G] [Group G']

/-- An additive group is *locally cyclic* if all its finitely generated subgroups are cyclic. -/
class IsLocallyAddCyclic (G : Type*) [AddGroup G] : Prop where
  isAddCyclic_of_isAddFG (H : AddSubgroup G) [IsAddFG H] : IsAddCyclic H

/-- A group is *locally cyclic* if all its finitely generated subgroups are cyclic. -/
@[to_additive existing]
class IsLocallyCyclic (G : Type*) [Group G] : Prop where
  isCyclic_of_isMulFG (H : Subgroup G) [IsMulFG H] : IsCyclic H

export IsLocallyCyclic (isCyclic_of_isMulFG)
export IsLocallyAddCyclic (isAddCyclic_of_isAddFG)

-- See note [lower instance priority]
@[to_additive]
instance (priority := 100) IsCyclic.isLocallyCyclic [IsCyclic G] : IsLocallyCyclic G where
  isCyclic_of_isMulFG _ := inferInstance

@[to_additive]
theorem IsLocallyCyclic.exists_zpowers_eq_closure_pair [IsLocallyCyclic G] (a b : G) :
    ∃ c, zpowers c = closure {a, b} :=
  (Subgroup.isCyclic_iff_exists_zpowers_eq _).mp (isCyclic_of_isMulFG _)

@[to_additive]
theorem isLocallyCyclic_iff_exists_mem_zpowers :
    IsLocallyCyclic G ↔ ∀ a b : G, ∃ c, a ∈ zpowers c ∧ b ∈ zpowers c := by
  refine ⟨fun _ a b ↦ ?_, fun h ↦ ⟨fun H _ ↦ ?_⟩⟩
  · obtain ⟨c, hc⟩ := IsLocallyCyclic.exists_zpowers_eq_closure_pair a b
    exact ⟨c, hc ▸ subset_closure (by simp), hc ▸ subset_closure (by simp)⟩
  · obtain ⟨S, hS, rfl⟩ := exists_finite_of_isMulFG H
    suffices ∃ c, closure S ≤ zpowers c from this.elim fun _ h ↦ isCyclic_of_le h
    clear ‹IsMulFG _›
    induction S, hS using Set.Finite.induction_on with
    | empty => exact ⟨1, by simp⟩
    | @insert a S _ _ ih =>
      obtain ⟨b, hb⟩ := ih
      obtain ⟨c, hac, hbc⟩ := h a b
      exact ⟨c, (closure_le _).mpr <| Set.insert_subset hac <|
        (closure_le _).mp <| hb.trans <| zpowers_le_of_mem hbc⟩

namespace IsLocallyCyclic

-- See note [lower instance priority]
@[to_additive]
instance (priority := 100) isMulCommutative [IsLocallyCyclic G] : IsMulCommutative G :=
  isMulCommutative_iff.mpr fun a b ↦ by
    obtain ⟨c, ⟨m, rfl⟩, ⟨n, rfl⟩⟩ := isLocallyCyclic_iff_exists_mem_zpowers.mp ‹_› a b
    exact zpow_mul_comm c m n

@[to_additive]
theorem of_surjective [IsLocallyCyclic G] (f : G →* G') (hf : Function.Surjective f) :
    IsLocallyCyclic G' := by
  simp_rw [isLocallyCyclic_iff_exists_mem_zpowers, hf.forall] at *
  intro a b
  obtain ⟨c, ha, hb⟩ := ‹∀ _ _ : G, _› a b
  exact ⟨f c, by simpa using mem_map_of_mem f ha, by simpa using mem_map_of_mem f hb⟩

@[to_additive]
theorem of_injective [IsLocallyCyclic G'] (f : G →* G') (hf : Function.Injective f) :
    IsLocallyCyclic G where
  isCyclic_of_isMulFG H _ :=
    have := isCyclic_of_isMulFG (H.map f)
    isCyclic_of_injective (f.subgroupMap H) (f.subgroupMap_injective H hf)

@[to_additive]
instance [IsLocallyCyclic G] (H : Subgroup G) : IsLocallyCyclic H :=
  .of_injective H.subtype H.subtype_injective

@[to_additive]
instance [IsLocallyCyclic G] (N : Subgroup G) [N.Normal] : IsLocallyCyclic (G ⧸ N) :=
  .of_surjective (QuotientGroup.mk' N) (QuotientGroup.mk'_surjective N)

end IsLocallyCyclic

@[to_additive]
theorem MulEquiv.isLocallyCyclic_iff (e : G ≃* G') : IsLocallyCyclic G ↔ IsLocallyCyclic G' :=
  ⟨fun _ ↦ .of_surjective e.toMonoidHom e.surjective,
    fun _ ↦ .of_injective e.toMonoidHom e.injective⟩

@[to_additive]
theorem isCyclic_iff_isMulFG_and_isLocallyCyclic : IsCyclic G ↔ IsMulFG G ∧ IsLocallyCyclic G := by
  refine ⟨fun h ↦ ⟨?_, inferInstance⟩, fun ⟨_, _⟩ ↦ topEquiv.isCyclic.mp (isCyclic_of_isMulFG ⊤)⟩
  obtain ⟨g, hg⟩ := isCyclic_iff_exists_zpowers_eq_top.mp h
  exact isMulFG_top_iff.mp (hg ▸ inferInstance)

/-! ### Ore's theorem -/

open scoped IsMulCommutative in
@[to_additive]
instance [IsLocallyCyclic G] : IsDistribLattice (Subgroup G) := by
  refine .of_inf_sup_le fun H K L x hx ↦ ?_
  obtain ⟨hxH, hx⟩ := mem_inf.mp hx
  obtain ⟨k, hk, l, hl, rfl⟩ := mem_sup.mp hx
  obtain ⟨c, hc⟩ := IsLocallyCyclic.exists_zpowers_eq_closure_pair k l
  obtain ⟨u, v, huv⟩ := mem_closure_pair.mp (hc ▸ mem_zpowers c)
  obtain ⟨i, rfl : c ^ i = k⟩ : k ∈ zpowers c := hc ▸ subset_closure (by simp)
  obtain ⟨j, rfl : c ^ j = l⟩ : l ∈ zpowers c := hc ▸ subset_closure (by simp)
  have key (m : ℤ) : c ^ (m * (i + j)) ∈ H := by
    simpa [← zpow_add, ← zpow_mul, mul_comm m] using zpow_mem hxH m
  have hx : c ^ (i * u * (i + j)) * c ^ (j * v * (i + j)) = c ^ i * c ^ j := by
    rw [← zpow_add, ← add_mul, zpow_mul, zpow_add c, zpow_mul, zpow_mul c j, huv, zpow_add]
  rw [← hx]
  refine mul_mem_sup ⟨key _, ?_⟩ ⟨key _, ?_⟩ <;> rw [mul_assoc, zpow_mul]
  exacts [zpow_mem hk _, zpow_mem hl _]

@[to_additive AddCommute.zsmul_eq_zsmul_iff_of_gcd_eq_one]
theorem Commute.zpow_eq_zpow_iff_of_gcd_eq_one {a b : G} {m n : ℤ} (hab : Commute a b)
    (hmn : m.gcd n = 1) : a ^ m = b ^ n ↔ ∃ c, a = c ^ n ∧ b = c ^ m := by
  refine ⟨fun h ↦ ⟨a ^ m.gcdB n * b ^ m.gcdA n, ?_⟩, by rintro ⟨c, rfl, rfl⟩; exact zpow_comm c n m⟩
  have key (x : G) : x = (x ^ n) ^ m.gcdB n * (x ^ m) ^ m.gcdA n := by
    rw [← zpow_mul, ← zpow_mul, ← zpow_add, add_comm, ← Int.gcd_eq_gcd_ab, hmn, Nat.cast_one,
      zpow_one]
  simp_rw [(hab.zpow_zpow _ _).mul_zpow, zpow_comm _ (m.gcdA n), zpow_comm _ (m.gcdB n)]
  exact ⟨h ▸ key a, h ▸ key b⟩

section IsDistribLattice

variable [IsDistribLattice (Subgroup G)]

@[to_additive]
theorem Subgroup.zpowers_inf_sup_zpowers_inf_zpowers_mul (a b : G) :
    zpowers a ⊓ zpowers b ⊔ zpowers a ⊓ zpowers (a * b) = zpowers a := by
  rw [← isDistribLattice_iff_inf_sup_left.mp ‹_›, inf_eq_left, zpowers_le]
  simpa using mul_mem (mem_sup_right (S := zpowers b) (mem_zpowers (a * b)))
    (mem_sup_left (inv_mem (mem_zpowers b)))

variable (G) in
@[to_additive]
theorem IsMulCommutative.of_isDistribLattice_subgroup : IsMulCommutative G := by
  refine isMulCommutative_iff.mpr fun a b ↦ ?_
  suffices zpowers a ≤ centralizer {b} from
    mem_centralizer_singleton_iff.mp (this (mem_zpowers a))
  rw [← zpowers_inf_sup_zpowers_inf_zpowers_mul a b, sup_le_iff]
  constructor <;> intro x ⟨⟨m, hm⟩, n, hn⟩ <;> rw [mem_centralizer_singleton_iff]
  · exact hn ▸ .zpow_self b n
  · have ha : Commute x a := hm ▸ .zpow_self a m
    simpa using ha.inv_right.mul_right (hn ▸ .zpow_self (a * b) n : Commute x (a * b))

@[to_additive]
theorem Subgroup.mem_zpowers_mul_of_disjoint {a b : G} (h : Disjoint (zpowers a) (zpowers b)) :
    a ∈ zpowers (a * b) ∧ b ∈ zpowers (a * b) := by
  have ha : a ∈ zpowers (a * b) := by
    rw [← zpowers_le, ← inf_eq_left]
    simpa [h.eq_bot] using zpowers_inf_sup_zpowers_inf_zpowers_mul a b
  exact ⟨ha, (mul_mem_cancel_left ha).mp (mem_zpowers _)⟩

open scoped IsMulCommutative in
@[to_additive]
private theorem exists_mem_zpowers_of_pow_prime_mem {a b : G} {p : ℕ} (hp : p.Prime)
    (h : b ^ p ∈ zpowers a) : ∃ c, a ∈ zpowers c ∧ b ∈ zpowers c := by
  have := IsMulCommutative.of_isDistribLattice_subgroup G
  obtain ⟨k, hk : a ^ k = b ^ p⟩ := h
  have hcop (n : ℤ) (hn : ¬ (p : ℤ) ∣ n) : n.gcd p = 1 :=
    (hp.coprime_iff_not_dvd.mpr <| by rwa [← Int.natCast_dvd]).symm
  by_cases hpk : (p : ℤ) ∣ k
  · obtain ⟨j, rfl⟩ := hpk
    obtain ⟨y, rfl⟩ : ∃ y, y * a ^ j = b := ⟨b * (a ^ j)⁻¹, by simp⟩
    have hy : y ^ p = 1 := by simpa [mul_pow, zpow_mul'] using hk
    suffices ∃ c, a ∈ zpowers c ∧ y ∈ zpowers c from
      this.imp fun c hc ↦ ⟨hc.1, mul_mem hc.2 (zpow_mem hc.1 j)⟩
    by_cases hya : Disjoint (zpowers a) (zpowers y)
    · exact ⟨_, mem_zpowers_mul_of_disjoint hya⟩
    · simp only [disjoint_def, not_forall] at hya
      obtain ⟨_, hna, ⟨n, rfl⟩, hn⟩ := hya
      have hyn : y ∈ zpowers (y ^ n) := by
        have := Fact.mk hp
        have hyp := orderOf_eq_prime hy (by rintro rfl; simp at hn)
        exact mem_zpowers_zpow_iff.mpr <| hyp ▸ hcop n (by rwa [← hyp, orderOf_dvd_iff_zpow_eq_one])
      exact ⟨a, mem_zpowers a, zpowers_le_of_mem hna hyn⟩
  · obtain ⟨c, rfl, rfl⟩ :=
      ((Commute.all a b).zpow_eq_zpow_iff_of_gcd_eq_one (hcop k hpk)).mp (by simpa)
    exact ⟨c, zpow_mem_zpowers c _, zpow_mem_zpowers c _⟩

@[to_additive]
private theorem exists_mem_zpowers_of_pow_mem {a b : G} {n : ℕ} (hn : n ≠ 0)
    (h : b ^ n ∈ zpowers a) : ∃ c, a ∈ zpowers c ∧ b ∈ zpowers c := by
  induction n using induction_on_primes generalizing b with
  | zero => contradiction
  | one => exact ⟨a, mem_zpowers a, by simpa using h⟩
  | prime_mul p n hp ih =>
    obtain ⟨c, hac, hbc⟩ := ih (right_ne_zero_of_mul hn) (b := b ^ p) (by rwa [← pow_mul])
    obtain ⟨d, hcd, hbd⟩ := exists_mem_zpowers_of_pow_prime_mem hp hbc
    exact ⟨d, zpowers_le_of_mem hcd hac, hbd⟩

end IsDistribLattice

@[to_additive]
theorem isDistribLattice_subgroup_iff_isLocallyCyclic :
    IsDistribLattice (Subgroup G) ↔ IsLocallyCyclic G := by
  refine ⟨fun _ ↦ isLocallyCyclic_iff_exists_mem_zpowers.mpr fun a b ↦ ?_, fun _ ↦ inferInstance⟩
  by_cases h : Disjoint (zpowers a) (zpowers b)
  · exact ⟨_, mem_zpowers_mul_of_disjoint h⟩
  · simp only [disjoint_def, not_forall] at h
    obtain ⟨_, ha, ⟨n, rfl⟩, hn⟩ := h
    obtain ⟨n, rfl | rfl⟩ := n.eq_nat_or_neg <;>
      exact exists_mem_zpowers_of_pow_mem (n := n) (by rintro rfl; simp at hn)
        (by simpa using ha)
