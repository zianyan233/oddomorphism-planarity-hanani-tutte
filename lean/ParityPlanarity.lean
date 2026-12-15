module

public import Mathlib.Data.ZMod.Basic
public import Mathlib.Data.Fintype.EquivFin
public import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.ByContra
import Mathlib.Tactic.SplitIfs
import Mathlib.Tactic.Tauto
import Lean.Elab.Tactic.Omega

@[expose] public section

open Finset
open scoped BigOperators
namespace ParityPlanarity

set_option linter.unusedSectionVars false

abbrev 𝔽 := ZMod 2

structure Graph (V E : Type*) where
  left : E → V
  right : E → V
  loopless : ∀ i, left i ≠ right i

variable {U I V E : Type*} [Fintype U] [Fintype I] [Fintype V] [DecidableEq U]
  [DecidableEq E] [DecidableEq V]
variable {F : Graph U I} {G : Graph V E}

def Graph.ends {W J : Type*} [DecidableEq W] (g : Graph W J) (i : J) : Finset W :=
  {g.left i, g.right i}

def Graph.indep {W J : Type*} [DecidableEq W] (g : Graph W J) (i j : J) : Prop :=
  Disjoint (g.ends i) (g.ends j)

def between (a b c : ℕ) : Prop := (a < c ∧ c < b) ∨ (b < c ∧ c < a)

instance (a b c : ℕ) : Decidable (between a b c) := by
  unfold between
  infer_instance

def crossing (a b c d : ℕ) : 𝔽 :=
  if (between a b c ↔ between a b d) then 0 else 1

def Graph.cr {W J : Type*} (g : Graph W J) (r : W → ℕ) (i j : J) : 𝔽 :=
  crossing (r (g.left i)) (r (g.right i)) (r (g.left j)) (r (g.right j))

def Graph.delta {W J : Type*} [DecidableEq W] (g : Graph W J)
    (s : W → J → 𝔽) (i j : J) : 𝔽 :=
  (∑ x ∈ g.ends i, s x j) + (∑ x ∈ g.ends j, s x i)

/-- The crossing-switch presentation of planarity (Schaefer, system P1);
    the separate paper cites the equivalence with drawing planarity. -/
def Graph.SwitchPlanar {W J : Type*} [DecidableEq W] (g : Graph W J) : Prop :=
  ∀ r : W → ℕ, Function.Injective r →
    ∃ s : W → J → 𝔽, ∀ i j, g.indep i j → g.cr r i j = g.delta s i j

structure Hom (F : Graph U I) (G : Graph V E) where
  v : U → V
  e : I → E
  maps_ends : ∀ i,
    (v (F.left i) = G.left (e i) ∧ v (F.right i) = G.right (e i)) ∨
    (v (F.left i) = G.right (e i) ∧ v (F.right i) = G.left (e i))

variable (p : Hom F G)

def vf (v : V) : Finset U := univ.filter (fun x => p.v x = v)
def ef (e : E) : Finset I := univ.filter (fun i => p.e i = e)
def inc (F : Graph U I) (x : U) (i : I) : 𝔽 := if x ∈ F.ends i then 1 else 0

structure IsOdd (p : Hom F G) where
  w : U → 𝔽
  vertex : ∀ v, (∑ x ∈ vf p v, w x) = 1
  local_sum : ∀ x e, p.v x ∈ G.ends e →
    (∑ i ∈ ef p e, inc F x i) = w x

theorem image_ends (i : I) : (F.ends i).image p.v = G.ends (p.e i) := by
  rcases p.maps_ends i with h | h
  · simp [Graph.ends, h.1, h.2]
  · simp [Graph.ends, h.1, h.2, pair_comm]

theorem mem_ends_of_lift {i : I} {e : E} (hi : i ∈ ef p e) {a : U}
    (ha : a ∈ F.ends i) : p.v a ∈ G.ends e := by
  have h : p.e i = e := by simpa [ef] using hi
  rw [← h, ← image_ends p i]
  exact mem_image_of_mem p.v ha

theorem indep_lift {i j : I} {e f : E} (hi : i ∈ ef p e) (hj : j ∈ ef p f)
    (hef : G.indep e f) : F.indep i j := by
  refine disjoint_left.mpr ?_
  intro a ha hb
  exact disjoint_left.mp hef (mem_ends_of_lift p hi ha) (mem_ends_of_lift p hj hb)

theorem trace_sum (q : U → 𝔽) (o : IsOdd p) (e : E) :
    (∑ i ∈ ef p e, ∑ x ∈ F.ends i, q x) =
      ∑ v ∈ G.ends e, ∑ x ∈ vf p v, o.w x * q x := by
  classical
  calc
    _ = ∑ x : U, ∑ i ∈ ef p e, inc F x i * q x := by
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro i _
      simp only [inc, ite_mul, one_mul, zero_mul]
      rw [← Finset.sum_filter]
      rw [Finset.filter_mem_eq_inter, Finset.univ_inter]
    _ = ∑ x : U, if p.v x ∈ G.ends e then o.w x * q x else 0 := by
      apply Finset.sum_congr rfl
      intro x _
      rw [← Finset.sum_mul]
      split_ifs with h
      · rw [o.local_sum x e h]
      · have hz : (∑ i ∈ ef p e, inc F x i) = 0 := by
          apply Finset.sum_eq_zero
          intro i hi
          have hnot : x ∉ F.ends i := fun ha => h (mem_ends_of_lift p hi ha)
          simp [inc, hnot]
        rw [hz, zero_mul]
    _ = _ := by
      simp only [vf, Finset.sum_filter]
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro x _
      by_cases h : p.v x ∈ G.ends e
      · simp [h]
      · simp [h]

theorem edges_odd (o : IsOdd p) (e : E) : (↑(ef p e).card : 𝔽) = 1 := by
  classical
  let b := G.left e
  have hb : b ∈ G.ends e := by simp [b, Graph.ends]
  have hcount (i : I) (hi : i ∈ ef p e) :
      (∑ x ∈ F.ends i, if p.v x = b then (1 : 𝔽) else 0) = 1 := by
    have h : p.e i = e := by simpa [ef] using hi
    rw [Graph.ends, Finset.sum_pair (F.loopless i)]
    rcases p.maps_ends i with h' | h' <;> rw [h] at h' <;>
      simp [b, h'.1, h'.2, Ne.symm (G.loopless e)]
  have hv (v : V) (_ : v ∈ G.ends e) :
      (∑ x ∈ vf p v, o.w x * (if p.v x = b then (1 : 𝔽) else 0)) =
        if v = b then 1 else 0 := by
    have aux (x : U) (hx : x ∈ vf p v) : p.v x = v := by simpa [vf] using hx
    by_cases h : v = b
    · rw [if_pos h]
      calc
        _ = ∑ x ∈ vf p v, o.w x := by
          exact Finset.sum_congr rfl (fun x hx => by simp [aux x hx, h])
        _ = 1 := o.vertex v
    · rw [if_neg h]
      exact Finset.sum_eq_zero (fun x hx => by simp [aux x hx, h])
  calc
    _ = ∑ i ∈ ef p e, (1 : 𝔽) := by simp
    _ = ∑ i ∈ ef p e, ∑ x ∈ F.ends i, if p.v x = b then (1 : 𝔽) else 0 :=
      Finset.sum_congr rfl (fun i hi => (hcount i hi).symm)
    _ = ∑ v ∈ G.ends e, ∑ x ∈ vf p v, o.w x * (if p.v x = b then (1 : 𝔽) else 0) :=
      trace_sum p _ o e
    _ = ∑ v ∈ G.ends e, if v = b then (1 : 𝔽) else 0 :=
      Finset.sum_congr rfl hv
    _ = 1 := by simp [hb]

def down (o : IsOdd p) (s : U → I → 𝔽) (v : V) (e : E) : 𝔽 :=
  ∑ x ∈ vf p v, o.w x * (∑ j ∈ ef p e, s x j)

theorem trace_delta (o : IsOdd p) (s : U → I → 𝔽) (e f : E) :
    (∑ i ∈ ef p e, ∑ j ∈ ef p f, F.delta s i j) = G.delta (down p o s) e f := by
  simp only [Graph.delta, Finset.sum_add_distrib]
  congr 1
  · calc
      _ = ∑ i ∈ ef p e, ∑ x ∈ F.ends i, ∑ j ∈ ef p f, s x j :=
        Finset.sum_congr rfl (fun i _ => Finset.sum_comm)
      _ = _ := trace_sum p _ o e
  · rw [Finset.sum_comm]
    calc
      _ = ∑ j ∈ ef p f, ∑ x ∈ F.ends j, ∑ i ∈ ef p e, s x i :=
        Finset.sum_congr rfl (fun j _ => Finset.sum_comm)
      _ = _ := trace_sum p _ o f

theorem crossing_swap_first (a b c d : ℕ) : crossing a b c d = crossing b a c d := by
  have h (x : ℕ) : between a b x ↔ between b a x := by
    unfold between
    tauto
  simp only [crossing, h]

theorem crossing_swap_second (a b c d : ℕ) : crossing a b c d = crossing a b d c := by
  simp only [crossing]
  split_ifs <;> tauto

theorem cross_lift (R : U → ℕ) (r : V → ℕ)
    (order : ∀ x y, p.v x ≠ p.v y → (R x < R y ↔ r (p.v x) < r (p.v y)))
    {i j : I} {e f : E} (hi : i ∈ ef p e) (hj : j ∈ ef p f)
    (hef : G.indep e f) : F.cr R i j = G.cr r e f := by
  have hij (x y : U) (hx : x ∈ F.ends i) (hy : y ∈ F.ends j) : p.v x ≠ p.v y :=
    fun h => disjoint_left.mp hef (mem_ends_of_lift p hi hx)
      (h ▸ mem_ends_of_lift p hj hy)
  have hbet (a b c : U) (ha : a ∈ F.ends i) (hb : b ∈ F.ends i) (hc : c ∈ F.ends j) :
      between (R a) (R b) (R c) ↔ between (r (p.v a)) (r (p.v b)) (r (p.v c)) := by
    simp only [between, order a c (hij a c ha hc), order c b (hij b c hb hc).symm,
      order b c (hij b c hb hc), order c a (hij a c ha hc).symm]
  have h : p.e i = e := by simpa [ef] using hi
  have h' : p.e j = f := by simpa [ef] using hj
  unfold Graph.cr
  calc
    _ = crossing (r (p.v (F.left i))) (r (p.v (F.right i)))
          (r (p.v (F.left j))) (r (p.v (F.right j))) := by
      simp only [crossing]
      have h₁ := hbet (F.left i) (F.right i) (F.left j) (by simp [Graph.ends])
        (by simp [Graph.ends]) (by simp [Graph.ends])
      have h₂ := hbet (F.left i) (F.right i) (F.right j) (by simp [Graph.ends])
        (by simp [Graph.ends]) (by simp [Graph.ends])
      simp only [h₁, h₂]
    _ = _ := by
      rcases p.maps_ends i with hp | hp <;> rw [h] at hp <;>
        rcases p.maps_ends j with hq | hq <;> rw [h'] at hq <;>
        rw [hp.1, hp.2, hq.1, hq.2]
      · rw [crossing_swap_second]
      · rw [crossing_swap_first]
      · rw [crossing_swap_first, crossing_swap_second]

theorem order_lift (r : V → ℕ) (hr : Function.Injective r) :
    ∃ R : U → ℕ, Function.Injective R ∧
      ∀ x y, p.v x ≠ p.v y → (R x < R y ↔ r (p.v x) < r (p.v y)) := by
  classical
  let n := Fintype.card U
  let t := Fintype.equivFin U
  let R := fun x => r (p.v x) * n + (t x).val
  have ht (x : U) : (t x).val < n := (t x).isLt
  have mono (x y : U) (h : r (p.v x) < r (p.v y)) : R x < R y := by
    dsimp [R]
    have hb : (r (p.v x) + 1) * n ≤ r (p.v y) * n :=
      Nat.mul_le_mul_right n h
    rw [Nat.add_mul, Nat.one_mul] at hb
    omega
  refine ⟨R, ?_, ?_⟩
  · intro x y h
    rcases lt_trichotomy (r (p.v x)) (r (p.v y)) with hh | hh | hh
    · exact (ne_of_lt (mono x y hh) h).elim
    · apply t.injective
      apply Fin.ext
      dsimp [R] at h
      rw [hh] at h
      omega
    · exact (ne_of_lt (mono y x hh) h.symm).elim
  · intro x y h
    refine ⟨?_, mono x y⟩
    intro hh
    by_contra! hbad
    have hrne : r (p.v x) ≠ r (p.v y) := fun he => h (hr he)
    exact (not_lt_of_ge (le_of_lt (mono y x (lt_of_le_of_ne hbad (Ne.symm hrne))))) hh

theorem oddomorphism_preserves (o : IsOdd p) (hF : F.SwitchPlanar) : G.SwitchPlanar := by
  classical
  intro r hr
  obtain ⟨R, hR, hord⟩ := order_lift p r hr
  obtain ⟨s, hs⟩ := hF R hR
  refine ⟨down p o s, ?_⟩
  intro e f hef
  calc
    G.cr r e f = ∑ i ∈ ef p e, ∑ j ∈ ef p f, G.cr r e f := by
      simp [Finset.sum_const, nsmul_eq_mul, edges_odd p o e, edges_odd p o f]
    _ = ∑ i ∈ ef p e, ∑ j ∈ ef p f, F.delta s i j := by
      apply Finset.sum_congr rfl
      intro i hi
      apply Finset.sum_congr rfl
      intro j hj
      rw [← cross_lift p R r hord hi hj hef, hs i j (indep_lift p hi hj hef)]
    _ = _ := trace_delta p o s e f

theorem edge_subgraph_preserves {J : Type*} (H : Graph U J) (incl : J → I)
    (hL : ∀ i, H.left i = F.left (incl i)) (hR : ∀ i, H.right i = F.right (incl i))
    (hF : F.SwitchPlanar) : H.SwitchPlanar := by
  intro r hr
  obtain ⟨s, hs⟩ := hF r hr
  refine ⟨fun x i => s x (incl i), ?_⟩
  intro i j hij
  have he (z : J) : H.ends z = F.ends (incl z) := by simp [Graph.ends, hL, hR]
  have hin : F.indep (incl i) (incl j) := by simpa [Graph.indep, he] using hij
  simpa [Graph.cr, Graph.delta, hL, hR, he] using hs (incl i) (incl j) hin

theorem weak_oddomorphism_preserves {J : Type*} [Fintype J]
    (H : Graph U J) (incl : J → I)
    (hL : ∀ i, H.left i = F.left (incl i)) (hR : ∀ i, H.right i = F.right (incl i))
    (witness : Hom H G) (o : IsOdd witness) (hF : F.SwitchPlanar) : G.SwitchPlanar :=
  oddomorphism_preserves witness o (edge_subgraph_preserves H incl hL hR hF)

end ParityPlanarity
