/-
Copyright (c) 2026 Felix Pernegger. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Felix Pernegger
-/
module

public import Mathlib.Combinatorics.SimpleGraph.Hamiltonian
public import Mathlib.Combinatorics.SimpleGraph.StronglyRegular

/-!
# The Petersen graph is not Hamiltonian

The Petersen graph is the graph whose vertices are the two-element subsets of a five-element set,
two of them being adjacent if and only if they are disjoint. It is a standard example of a connected
3-regular graph which is not Hamiltonian, which is what we show in this file.

The proof only uses that the Petersen graph is strongly regular with parameters `(10, 3, 0, 1)`, so
it has no cycles of length 3 or 4. Number the vertices along a Hamiltonian cycle by `Fin 10`. As the
graph is 3-regular, each vertex has a neighbor which is not next to it on the Hamiltonian cycle.
This neighbor must be 4, 5 or 6 steps away, as there would be a cycle of length 3 or 4 otherwise.
If some vertex `i` is adjacent to `i + 4`, then every possible such neighbor of `i + 5` yields a
cycle of length 3 or 4. Otherwise, every vertex `i` is adjacent to `i + 5`, and `0, 5, 6, 1` is a
cycle of length 4.

## Main definitions

* `SimpleGraph.petersenGraph`: the Petersen graph.

## Main results

* `SimpleGraph.isSRGWith_petersenGraph`: the Petersen graph is strongly regular with parameters
  `(10, 3, 0, 1)`.
* `SimpleGraph.connected_petersenGraph`: the Petersen graph is connected.
* `SimpleGraph.not_isHamiltonian_petersenGraph`: the Petersen graph is not Hamiltonian.
-/

@[expose] public section

namespace SimpleGraph

open Finset

/-- A strongly regular graph with parameters `(10, 3, 0, 1)` is not Hamiltonian. (The Petersen graph
is the only such graph up to isomorphism, but we do not need this.) -/
theorem IsSRGWith.not_isHamiltonian {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] (hG : G.IsSRGWith 10 3 0 1) : ¬G.IsHamiltonian := by
  intro h
  rw [isHamiltonian_iff_cycleGraph_isContained (by simp [hG.card]), hG.card] at h
  obtain ⟨f⟩ := h
  have hf : Function.Surjective f :=
    ((Fintype.bijective_iff_injective_and_card f).2 ⟨f.injective, by simp [hG.card]⟩).surjective
  have succ {i j : Fin 10} (hij : j = i + 1) : G.Adj (f i) (f j) :=
    f.toHom.map_adj (by simp [cycleGraph_adj, hij])
  have triangle {i j k : Fin 10} (hij : G.Adj (f i) (f j)) (hik : G.Adj (f i) (f k)) :
      ¬G.Adj (f j) (f k) := fun hjk ↦
    (Fintype.card_eq_zero_iff.1 (hG.of_adj _ _ hij)).false ⟨f k, hik, hjk⟩
  have square {i j k l : Fin 10} (hij : i ≠ j) (hkl : k ≠ l) (hik : G.Adj (f i) (f k))
      (hkj : G.Adj (f k) (f j)) (hjl : G.Adj (f j) (f l)) : ¬G.Adj (f l) (f i) := fun hli ↦ by
    have hle := (hG.of_not_adj (f.injective.ne hij) (triangle hik.symm hkj)).le
    exact hkl <| f.injective <| congrArg Subtype.val <|
      Fintype.card_le_one_iff.1 hle ⟨f k, hik, hkj.symm⟩ ⟨f l, hli.symm, hjl⟩
  -- Every vertex has a neighbor which is not next to it on the cycle.
  have chord (i : Fin 10) :
      G.Adj (f i) (f (i + 4)) ∨ G.Adj (f i) (f (i + 5)) ∨ G.Adj (f i) (f (i + 6)) := by
    obtain ⟨v, hv, hv'⟩ : ∃ v ∈ G.neighborFinset (f i), v ∉ ({f (i + 1), f (i + 9)} : Finset V) :=
      exists_mem_notMem_of_card_lt_card <| card_le_two.trans_lt <| by simp [hG.regular.degree_eq]
    obtain ⟨j, rfl⟩ := hf v
    rw [mem_neighborFinset] at hv
    have h1 : j ≠ i + 1 := by grind
    have h9 : j ≠ i + 9 := by grind
    have h0 : j ≠ i := by grind [G.irrefl]
    have h2 : j ≠ i + 2 := by
      rintro rfl; exact triangle (succ rfl) hv (succ (by lia))
    have h8 : j ≠ i + 8 := by
      rintro rfl; exact triangle (succ (i := i + 9) (by lia)).symm hv (succ (by lia)).symm
    have h3 : j ≠ i + 3 := by
      rintro rfl
      exact square (j := i + 2) (k := i + 1) (by lia) (by lia) (succ rfl) (succ (by lia))
        (succ (by lia)) hv.symm
    have h7 : j ≠ i + 7 := by
      rintro rfl
      exact square (j := i + 8) (l := i + 9) (by lia) (by lia) hv (succ (by lia)) (succ (by lia))
        (succ (by lia))
    obtain rfl | rfl | rfl : j = i + 4 ∨ j = i + 5 ∨ j = i + 6 := by lia
    all_goals simp [hv]
  have h4 (i : Fin 10) : ¬G.Adj (f i) (f (i + 4)) := by
    intro hi
    have h45 : G.Adj (f (i + 4)) (f (i + 5)) := succ (by lia)
    obtain h | h | h := chord (i + 5)
    · exact square (by lia) (by lia) hi h45 h (succ (by lia))
    · rw [show i + 5 + 5 = i by lia] at h
      exact triangle hi h.symm h45
    · exact square (by lia) (by lia) hi h45 h (succ (by lia)).symm
  have h5 (i : Fin 10) : G.Adj (f i) (f (i + 5)) := by
    obtain h | h | h := chord i
    · exact (h4 i h).elim
    · exact h
    · refine (h4 (i + 6) ?_).elim
      rw [show i + 6 + 4 = i by lia]
      exact h.symm
  exact square (i := 0) (j := 6) (k := 5) (l := 1) (by lia) (by lia) (h5 0) (succ rfl) (h5 1).symm
    (succ (i := 0) rfl).symm

/-- The Petersen graph, a notable simple graph on 10 vertices. Its vertices are the two-element
subsets of `Fin 5`, two of them being adjacent if and only if they are disjoint. -/
def petersenGraph : SimpleGraph {s : Finset (Fin 5) // #s = 2} where
  Adj s t := Disjoint s.val t.val
  symm := ⟨fun _ _ h ↦ h.symm⟩
  loopless := ⟨fun s hs ↦ by simpa [disjoint_self.1 hs] using s.property⟩

instance : DecidableRel petersenGraph.Adj :=
  fun s t ↦ inferInstanceAs <| Decidable (Disjoint s.val t.val)

/-- The Petersen graph is strongly regular with parameters `(10, 3, 0, 1)`. In particular, it is
3-regular. -/
theorem isSRGWith_petersenGraph : petersenGraph.IsSRGWith 10 3 0 1 where
  card := by decide
  regular := by unfold IsRegularOfDegree; decide +kernel
  of_adj := by decide +kernel
  of_not_adj := by unfold Pairwise; decide +kernel

/-- The Petersen graph is connected. -/
theorem connected_petersenGraph : petersenGraph.Connected := by
  have : Nontrivial {s : Finset (Fin 5) // #s = 2} :=
    Fintype.one_lt_card_iff_nontrivial.1 (by simp [isSRGWith_petersenGraph.card])
  have hne : petersenGraph ≠ ⊤ := ne_top_iff_exists_not_adj.2 (by decide +kernel)
  exact connected_of_ediam_ne_top <| by simp [isSRGWith_petersenGraph.ediam_eq_two hne]

/-- The Petersen graph is not Hamiltonian. -/
theorem not_isHamiltonian_petersenGraph : ¬petersenGraph.IsHamiltonian :=
  isSRGWith_petersenGraph.not_isHamiltonian

end SimpleGraph
