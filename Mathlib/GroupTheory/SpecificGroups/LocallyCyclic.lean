/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.GroupTheory.Finiteness
public import Mathlib.GroupTheory.SpecificGroups.Cyclic
public import Mathlib.Order.IsDistribLattice
public import Mathlib.RingTheory.Coprime.Lemmas

/-!
# Locally cyclic groups

A group is locally cyclic if every finitely generated subgroup is cyclic.
Ore's theorem characterizes these groups by distributivity of their subgroup lattice.
-/

@[expose] public section

open Subgroup

/-- An additive group is locally cyclic if every finitely generated subgroup is cyclic. -/
class IsLocallyAddCyclic (G : Type*) [AddGroup G] : Prop where
  isAddCyclic_of_fg : ∀ H : AddSubgroup G, H.FG → IsAddCyclic H

/-- A group is locally cyclic if every finitely generated subgroup is cyclic. -/
@[to_additive existing]
class IsLocallyCyclic (G : Type*) [Group G] : Prop where
  isCyclic_of_fg : ∀ H : Subgroup G, H.FG → IsCyclic H

variable {G : Type*} [Group G]

@[to_additive]
instance (priority := 100) IsCyclic.isLocallyCyclic [IsCyclic G] : IsLocallyCyclic G :=
  ⟨fun _ _ ↦ inferInstance⟩

@[to_additive]
theorem IsLocallyCyclic.isCyclic [IsLocallyCyclic G] [Group.FG G] : IsCyclic G :=
  topEquiv.isCyclic.mp <| isCyclic_of_fg ⊤ inferInstance

@[to_additive]
theorem IsLocallyCyclic.exists_zpowers [IsLocallyCyclic G] (x y : G) :
    ∃ z : G, x ∈ zpowers z ∧ y ∈ zpowers z := by
  have ⟨z, hz⟩ := (zpowers x ⊔ zpowers y).isCyclic_iff_exists_zpowers_eq.mp
    (isCyclic_of_fg _ inferInstance)
  exact ⟨z, hz.ge (mem_sup_left (mem_zpowers x)), hz.ge (mem_sup_right (mem_zpowers y))⟩

@[to_additive]
theorem isLocallyCyclic_iff_exists_zpowers :
    IsLocallyCyclic G ↔ ∀ x y : G, ∃ z : G, x ∈ zpowers z ∧ y ∈ zpowers z := by
  refine ⟨fun _ ↦ IsLocallyCyclic.exists_zpowers, fun h ↦ ⟨fun H hH ↦ ?_⟩⟩
  obtain ⟨s, rfl, hs⟩ := H.fg_iff.mp hH
  clear hH
  induction s, hs using Set.Finite.induction_on with
  | empty => rw [closure_empty]; infer_instance
  | @insert x s _ _ ih =>
    have ⟨y, hy⟩ := (closure s).isCyclic_iff_exists_zpowers_eq.mp ih
    have ⟨z, hx, hz⟩ := h x y
    rw [← Set.singleton_union, closure_union, ← zpowers_eq_closure, ← hy]
    exact isCyclic_of_le (sup_le (zpowers_le.mpr hx) (zpowers_le.mpr hz))

@[to_additive]
instance (priority := 100) IsLocallyCyclic.isMulCommutative [IsLocallyCyclic G] :
    IsMulCommutative G where
  is_comm.comm x y := by
    obtain ⟨z, ⟨m, rfl⟩, ⟨n, rfl⟩⟩ := exists_zpowers x y
    exact zpow_mul_comm z m n

variable {G' : Type*} [Group G']

@[to_additive]
theorem IsLocallyCyclic.of_injective [IsLocallyCyclic G']
    (f : G →* G') (hf : Function.Injective f) : IsLocallyCyclic G where
  isCyclic_of_fg H hH := by
    have := isCyclic_of_fg (H.map f) inferInstance
    exact isCyclic_of_injective _ (f.subgroupMap_injective H hf)

@[to_additive]
instance Subgroup.isLocallyCyclic [IsLocallyCyclic G] (H : Subgroup G) : IsLocallyCyclic H :=
  .of_injective H.subtype H.subtype_injective

@[to_additive]
theorem IsLocallyCyclic.of_surjective [IsLocallyCyclic G]
    (f : G →* G') (hf : Function.Surjective f) : IsLocallyCyclic G' := by
  refine isLocallyCyclic_iff_exists_zpowers.mpr fun x y ↦ ?_
  obtain ⟨x, rfl⟩ := hf x
  obtain ⟨y, rfl⟩ := hf y
  obtain ⟨z, ⟨m, rfl⟩, ⟨n, rfl⟩⟩ := exists_zpowers x y
  exact ⟨f z, ⟨m, (map_zpow f z m).symm⟩, ⟨n, (map_zpow f z n).symm⟩⟩

@[to_additive]
instance QuotientGroup.isLocallyCyclic [IsLocallyCyclic G] (N : Subgroup G) [N.Normal] :
    IsLocallyCyclic (G ⧸ N) :=
  .of_surjective (QuotientGroup.mk' N) (QuotientGroup.mk'_surjective N)

@[to_additive]
lemma Commute.exists_zpow_eq_of_zpow_eq_zpow {x y : G} (h : Commute x y) {m n : ℤ}
    (he : x ^ m = y ^ n) (hc : IsCoprime m n) : ∃ z : G, z ^ n = x ∧ z ^ m = y := by
  have ⟨a, b, hab⟩ := hc
  refine ⟨y ^ a * x ^ b, ?_, ?_⟩
  · rw [(h.symm.zpow_zpow _ _).mul_zpow, zpow_comm y, ← he, ← zpow_mul', ← zpow_mul,
      ← zpow_add, hab, zpow_one]
  · rw [(h.symm.zpow_zpow _ _).mul_zpow, zpow_comm x, he, ← zpow_mul, ← zpow_mul',
      ← zpow_add, hab, zpow_one]

namespace Subgroup

@[to_additive]
lemma relIndex_zpowers_dvd_of_zpow_mem {H : Subgroup G} {x : G} {n : ℤ} (h : x ^ n ∈ H) :
    (H.relIndex (zpowers x) : ℤ) ∣ n := by
  have hd := relIndex_dvd_of_le_left (zpowers x) (zpowers_le.mpr h)
  rw [relIndex_zpowers_zpow] at hd
  exact (Int.natCast_dvd_natCast.mpr hd).trans (Int.gcd_dvd_left ..)

@[to_additive]
lemma le_of_coprime_relIndex_of_card_dvd {H K : Subgroup G} [Finite ↥(H ⊓ K)]
    (hc : (K.relIndex H).Coprime (H.relIndex K)) (h : Nat.card H ∣ Nat.card K) : H ≤ K := by
  rw [← relIndex_mul_card K H, ← relIndex_mul_card H K, inf_comm K] at h
  exact relIndex_eq_one.mp <| hc.eq_one_of_dvd <| Nat.dvd_of_mul_dvd_mul_right Nat.card_pos h

variable [IsDistribLattice (Subgroup G)]

@[to_additive]
private lemma mul_mem_inf_zpowers_sup_inf_zpowers (x y : G) :
    x * y ∈ zpowers (x * y) ⊓ zpowers x ⊔ zpowers (x * y) ⊓ zpowers y := by
  let := IsDistribLattice.toDistribLattice (Subgroup G)
  rw [← inf_sup_left]
  exact ⟨mem_zpowers _, mul_mem_sup (mem_zpowers _) (mem_zpowers _)⟩

@[to_additive]
theorem isMulCommutative_of_isDistribLattice : IsMulCommutative G where
  is_comm.comm x y := by
    -- Both intersections centralize x, so their join contains only elements commuting with x.
    apply (IsLeftRegular.all x).commute_mul_left_iff.mp
    apply mem_centralizer_singleton_iff.mp
    refine (sup_le (inf_le_right.trans (zpowers_le_centralizer_singleton x)) ?_)
      (mul_mem_inf_zpowers_sup_inf_zpowers x y)
    intro z hz
    have hxy := mem_centralizer_singleton_iff.mp (zpowers_le_centralizer_singleton _ hz.1)
    have hy := mem_centralizer_singleton_iff.mp (zpowers_le_centralizer_singleton _ hz.2)
    exact mem_centralizer_singleton_iff.mpr (by simpa using hxy.mul_right hy.inv_right)

open scoped IsMulCommutative in
@[to_additive]
theorem coprime_relIndex_zpowers (x y : G) :
    ((zpowers x).relIndex (zpowers y)).Coprime ((zpowers y).relIndex (zpowers x)) := by
  have : IsMulCommutative G := isMulCommutative_of_isDistribLattice
  -- Split the product into powers with complementary exponents in the two subgroups.
  have ⟨u, hu, v, hv, he⟩ := mem_sup.mp (mul_mem_inf_zpowers_sup_inf_zpowers x y)
  obtain ⟨n, rfl⟩ := mem_zpowers_iff.mp hu.1
  have hx : (x * y) ^ n ∈ zpowers x := hu.2
  have hy : (x * y) ^ (1 - n) ∈ zpowers y := by
    rw [zpow_sub, zpow_one, mul_comm, inv_mul_eq_iff_eq_mul.mpr he.symm]
    exact hv.2
  rw [mul_zpow, mul_mem_cancel_left (zpow_mem_zpowers x n)] at hx
  rw [mul_zpow, mul_mem_cancel_right (zpow_mem_zpowers y _)] at hy
  refine Nat.Coprime.of_dvd (Int.ofNat_dvd_left.mp (relIndex_zpowers_dvd_of_zpow_mem hx))
    (Int.ofNat_dvd_left.mp (relIndex_zpowers_dvd_of_zpow_mem hy)) ?_
  simp [Nat.coprime_iff_gcd_eq_one, ← Int.gcd_eq_natAbs_gcd_natAbs, Int.gcd_sub_self_right]

@[to_additive]
lemma mem_zpowers_of_orderOf_dvd {x y : G} (hx : IsOfFinOrder x) (h : orderOf x ∣ orderOf y) :
    x ∈ zpowers y := by
  rw [← Nat.card_zpowers, ← Nat.card_zpowers y] at h
  have := hx.finite_zpowers
  have : Finite ↥(zpowers x ⊓ zpowers y) :=
    Finite.of_injective (inclusion inf_le_left) (inclusion_injective _)
  exact le_of_coprime_relIndex_of_card_dvd (coprime_relIndex_zpowers y x) h (mem_zpowers x)

@[to_additive]
lemma exists_zpowers_of_orderOf_eq_zero {x y : G} (hx : orderOf x = 0) (hy : orderOf y = 0) :
    ∃ z : G, x ∈ zpowers z ∧ y ∈ zpowers z := by
  -- A generator of the intersection gives a relation whose exponents are the two indices
  -- up to sign, since both cyclic groups are infinite.
  have ⟨z, hz⟩ := (zpowers x ⊓ zpowers y).isCyclic_iff_exists_zpowers_eq.mp
    (isCyclic_of_le inf_le_left)
  have hz' := hz.le (mem_zpowers z)
  have ⟨m, hm⟩ := mem_zpowers_iff.mp hz'.1
  have ⟨n, hn⟩ := mem_zpowers_iff.mp hz'.2
  have hc := coprime_relIndex_zpowers y x
  rw [← inf_relIndex_left, ← inf_relIndex_right (zpowers x) (zpowers y), ← hz,
    ← hm, relIndex_zpowers_zpow, hm, ← hn, relIndex_zpowers_zpow, hx, hy] at hc
  have hmn : IsCoprime m n := by
    rw [Int.isCoprime_iff_gcd_eq_one, Int.gcd_eq_natAbs_gcd_natAbs, ← Nat.coprime_iff_gcd_eq_one]
    simpa using hc
  have h : Commute x y := isMulCommutative_of_isDistribLattice.is_comm.comm x y
  have ⟨w, hwx, hwy⟩ := h.exists_zpow_eq_of_zpow_eq_zpow (hm.trans hn.symm) hmn
  exact ⟨w, ⟨n, hwx⟩, ⟨m, hwy⟩⟩

end Subgroup

@[to_additive]
theorem isLocallyCyclic_of_isDistribLattice [IsDistribLattice (Subgroup G)] :
    IsLocallyCyclic G := by
  apply isLocallyCyclic_iff_exists_zpowers.mpr
  intro x y
  by_cases hx : IsOfFinOrder x <;> by_cases hy : IsOfFinOrder y
  · have h : Commute x y := isMulCommutative_of_isDistribLattice.is_comm.comm x y
    have ⟨z, _, hz⟩ := h.exists_orderOf_eq_lcm G
    exact ⟨z, mem_zpowers_of_orderOf_dvd hx (hz ▸ Nat.dvd_lcm_left _ _),
      mem_zpowers_of_orderOf_dvd hy (hz ▸ Nat.dvd_lcm_right _ _)⟩
  · exact ⟨y, mem_zpowers_of_orderOf_dvd hx (by simp [orderOf_eq_zero hy]), mem_zpowers y⟩
  · exact ⟨x, mem_zpowers x, mem_zpowers_of_orderOf_dvd hy (by simp [orderOf_eq_zero hx])⟩
  · exact exists_zpowers_of_orderOf_eq_zero (orderOf_eq_zero hx) (orderOf_eq_zero hy)

@[to_additive]
theorem IsLocallyCyclic.exists_coprime_zpow_eq_zpow [IsLocallyCyclic G] (x y : G) :
    ∃ m n : ℤ, IsCoprime m n ∧ x ^ m = y ^ n := by
  obtain ⟨z, ⟨i, rfl⟩, ⟨j, rfl⟩⟩ := exists_zpowers x y
  rcases Nat.eq_zero_or_pos (i.gcd j) with h | h
  · obtain ⟨rfl, rfl⟩ := Int.gcd_eq_zero_iff.mp h
    exact ⟨1, 1, isCoprime_one_left, rfl⟩
  obtain ⟨d, a, b, _, hab, rfl, rfl⟩ := Int.exists_gcd_one' h
  refine ⟨b, a, (Int.isCoprime_iff_gcd_eq_one.mpr hab).symm, ?_⟩
  simp_rw [zpow_mul']
  exact zpow_comm ..

open scoped IsMulCommutative in
@[to_additive]
instance IsLocallyCyclic.isDistribLattice_subgroup [IsLocallyCyclic G] :
    IsDistribLattice (Subgroup G) := by
  refine IsDistribLattice.of_inf_sup_le fun H K L z hz ↦ ?_
  obtain ⟨x, hx, y, hy, rfl⟩ := mem_sup.mp hz.2
  have ⟨m, n, ⟨a, b, hab⟩, he⟩ := exists_coprime_zpow_eq_zpow x y
  have hxy : x * y ∈ H := hz.1
  -- The two powers lie in the respective intersections and generate the product by Bézout.
  have hK : (x * y) ^ n ∈ K := by
    rw [mul_zpow, ← he, ← zpow_add]
    exact K.zpow_mem hx _
  have hL : (x * y) ^ m ∈ L := by
    rw [mul_zpow, he, ← zpow_add]
    exact L.zpow_mem hy _
  have h := mul_mem_sup ((H ⊓ K).zpow_mem ⟨H.zpow_mem hxy n, hK⟩ b)
    ((H ⊓ L).zpow_mem ⟨H.zpow_mem hxy m, hL⟩ a)
  rwa [← zpow_mul', ← zpow_mul', ← zpow_add, add_comm, hab, zpow_one] at h

/-- **Ore's theorem** on distributive subgroup lattices. -/
@[to_additive /-- **Ore's theorem** on distributive additive subgroup lattices. -/]
theorem isDistribLattice_subgroup_iff_isLocallyCyclic :
    IsDistribLattice (Subgroup G) ↔ IsLocallyCyclic G :=
  ⟨fun _ ↦ isLocallyCyclic_of_isDistribLattice, fun _ ↦ inferInstance⟩
