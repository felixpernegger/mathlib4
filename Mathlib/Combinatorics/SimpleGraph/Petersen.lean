/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

import Mathlib.Combinatorics.SimpleGraph.Coloring.Constructions

/-!
# The Petersen graph

We define the Petersen graph and prove that it is not Hamiltonian by considering the
coloring obtained by alternating two colors along a hypothetical Hamiltonian cycle.
-/

@[expose] public section

open Finset

namespace SimpleGraph

/-- The Petersen graph, with an outer pentagon on the vertices `(false, i)`, an inner
pentagram on the vertices `(true, i)`, and a spoke joining each pair with the same index. -/
@[simps -isSimp]
def petersenGraph : SimpleGraph (Bool × Fin 5) where
  Adj v w :=
    if v.1 = w.1 then
      v.2 - w.2 = (if v.1 then 2 else 1) ∨ w.2 - v.2 = (if v.1 then 2 else 1)
    else v.2 = w.2
  symm := ⟨by decide⟩
  loopless := ⟨by decide⟩

instance : DecidableRel petersenGraph.Adj := by unfold petersenGraph; infer_instance

theorem isRegularOfDegree_petersenGraph : petersenGraph.IsRegularOfDegree 3 := by
  unfold IsRegularOfDegree
  decide

/-- Two distinct vertices of the Petersen graph are nonadjacent exactly when they have a
common neighbor. -/
lemma petersenGraph_not_adj_iff {x y : Bool × Fin 5} (h : x ≠ y) :
    ¬petersenGraph.Adj x y ↔ ∃ z, petersenGraph.Adj x z ∧ petersenGraph.Adj y z := by
  decide +revert

/-- Alternating colors around a Hamiltonian cycle gives two equal color classes.
Since the graph is cubic, each vertex has at most one neighbor of its own color. -/
private lemma exists_coloring_of_isHamiltonian (h : petersenGraph.IsHamiltonian) :
    ∃ c : Bool × Fin 5 → Bool, (∀ b, #{v | c v = b} = 5) ∧
      ∀ v x y, petersenGraph.Adj v x → petersenGraph.Adj v y →
        c v = c x → c v = c y → x = y := by
  rw [isHamiltonian_iff_cycleGraph_isContained (by decide),
    show Fintype.card (Bool × Fin 5) = 10 by simp] at h
  obtain ⟨f⟩ := h
  let e := Equiv.ofBijective f ((Fintype.bijective_iff_injective_and_card f).mpr
    ⟨f.injective, by simp⟩)
  let parity := cycleGraph.bicoloringOfEven 10 (by decide)
  let c (v : Bool × Fin 5) := parity (e.symm v)
  refine ⟨c, fun b ↦ ?_, ?_⟩
  · have hb : ∀ b, #{i | parity i = b} = 5 := by decide
    exact (card_equiv e.symm (by simp [c])).trans (hb b)
  intro v x y hx hy hcx hcy
  suffices #{w ∈ petersenGraph.neighborFinset v | c w = c v} ≤ 1 from
    card_le_one_iff.mp this (by simp [hx, hcx]) (by simp [hy, hcy])
  have hsum := card_filter_add_card_filter_not (s := petersenGraph.neighborFinset v)
    (fun w ↦ c w = c v)
  rw [card_neighborFinset_eq_degree, isRegularOfDegree_petersenGraph v] at hsum
  suffices 2 ≤ #{w ∈ petersenGraph.neighborFinset v | c w ≠ c v} by lia
  obtain ⟨i, rfl⟩ := e.surjective v
  rw [← cycleGraph_degree_three_le (n := 7) (v := i), ← card_neighborFinset_eq_degree]
  refine card_le_card_of_injOn e ?_ e.injective.injOn
  simp only [Set.MapsTo, mem_coe, mem_filter, mem_neighborFinset, c, e.symm_apply_apply]
  exact fun _ hij ↦ ⟨f.toHom.map_adj hij, parity.valid hij.symm⟩

/-- The Petersen graph is not Hamiltonian. -/
theorem not_isHamiltonian_petersenGraph : ¬petersenGraph.IsHamiltonian := by
  intro h
  obtain ⟨c, hcard, huniq⟩ := exists_coloring_of_isHamiltonian h
  -- The outer pentagon has a monochromatic edge.
  obtain ⟨x, y, hxy, heq⟩ : ∃ x y, petersenGraph.Adj x y ∧ c x = c y := by
    by_contra! h
    let d : (cycleGraph 5).Coloring Bool := .mk (fun i ↦ c (false, i))
      fun {i j} hij ↦ h _ _ (by simpa [petersenGraph_adj, cycleGraph_adj] using hij)
    have := d.even_length_iff_congr (cycleGraph.cycle 2)
    simp [Nat.even_iff] at this
  -- Every vertex of the opposite color is adjacent to one of the endpoints.
  have hsub : ({v | c v = !c x} : Finset _) ⊆ (petersenGraph.neighborFinset x).erase y ∪
      (petersenGraph.neighborFinset y).erase x := by
    intro v hv
    have hvx := (mem_filter.mp hv).2
    have hne : v ≠ x := by grind
    have hne' : v ≠ y := by grind
    suffices petersenGraph.Adj x v ∨ petersenGraph.Adj y v by simpa [hne, hne']
    by_contra! h
    -- Otherwise, common neighbors with the endpoints both have the color of v.
    obtain ⟨a, hxa, hva⟩ := (petersenGraph_not_adj_iff hne.symm).mp h.1
    obtain ⟨b, hyb, hvb⟩ := (petersenGraph_not_adj_iff hne'.symm).mp h.2
    have ha : c v = c a := by
      rw [hvx, Bool.not_eq_iff]
      exact fun e ↦ h.2 ((huniq x y a hxy hxa heq e).symm ▸ hva.symm)
    have hb : c v = c b := by
      rw [hvx, heq, Bool.not_eq_iff]
      exact fun e ↦ h.1 ((huniq y x b hxy.symm hyb heq.symm e).symm ▸ hvb.symm)
    obtain rfl := huniq v a b hva hvb ha hb
    exact (petersenGraph_not_adj_iff hxy.ne).mpr ⟨a, hxa, hyb⟩ hxy
  -- Each endpoint has only two neighbors besides the other endpoint.
  have hle := (card_le_card hsub).trans (card_union_le _ _)
  simp [hcard, card_erase_of_mem, hxy, hxy.symm, isRegularOfDegree_petersenGraph.degree_eq] at hle

end SimpleGraph
