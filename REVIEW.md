# Adversarial review

## Problem admission and exact scope

The target is the proof explicitly requested in §7 of the LICS 2026 publication, not the already established truth of Lemma 2.7(a). The result replaces the quantum-isomorphism argument with classical graph drawing and parity. It makes no claim about the one-vortex question. The preceding alternative targets of zero-adaptivity 1-bit means, root anti-concentration, and bounded-cliquewidth indistinguishability were dropped after finding prior answers; none is substituted for the locked target.

## Audit of the proof

1. **The source drawing is not assumed to be an embedding.** A convex vertex order can force crossings in a planar graph (the verifier includes K4). The algebraic Hanani–Tutte criterion starts from any drawing. Planarity supplies a solution from that drawing, not zero crossing bits in the initial drawing.
2. **Adjacent edges are excluded.** If the target edges are independent, the source edges have four different image vertices. They cannot share an endpoint. Source and target endpoints alternate identically, because grouping by fibre preserves the order of any four distinct images. No relation between crossings of edges whose image edges share a vertex is needed.
3. **Edge fibres are odd, not assumed singleton.** Taking either target endpoint counts each lifted edge once, since the source is loopless and a homomorphism maps both endpoints bijectively onto the endpoints of the image edge. The local per-edge counts sum to one by the vertex-fibre condition. The certificate replay uses seven lifts over each edge.
4. **Local parity cannot be replaced by edge-fibre parity.** In the disjoint-edge lift of K3,3, there is one lift for each edge and one designated odd vertex per fibre, yet no consistent local parity at the designated vertices. Odd edge fibres alone transfer the right-hand side, not the switches. Conversely the planar prism cover of K3,3 has all local parities odd but violates the odd vertex-fibre condition.
5. **Switch variables have the right domain.** Whenever v is not incident with f, no vertex above v lies on an edge above f. The transfer therefore uses only allowed switch variables. In Lean the cochains are total functions; incident coordinates are never used in a valid equation.
6. **Weak is not the same as strong.** Restrict to the actual witness, including its actual edge set; taking a whole fibre-induced subgraph could change incidence parities. In Lean the edge witness may be represented on the original vertex set: add missing vertices to the witness as isolated with weight zero in the algebraic parity predicate. This does not assert that such vertices are non-odd in the paper's vacuous isolated-vertex definition.
7. **The cited theorem is the strong version.** Evenness of independent pairs is all that is obtained. Schaefer's system P1 handles precisely independent pairs. The weak Hanani–Tutte theorem alone is insufficient.
8. **No finiteness truncation of the universal statement.** The exact script checks a nontrivial positive witness in all 120 target orders with two tie orders, a connected subdivision of K4 in all 24 target orders with two tie orders, two failed-hypothesis witnesses, and the all-row obstruction for K5 and K3,3 in every order. These are diagnostics. The proof and Lean transfer quantify over all finite graphs.

## Distinct routes exercised

- The productive route transfers a solution to the target linear system, not a geometric drawing made by contracting disconnected fibres.
- The dual route lifts a linear contradiction row-by-row; it is the same coefficient identity applied to a left-nullspace witness. The finite K5/K3,3 obstruction replays exercise this view independently.
- A direct drawing-by-contraction route is unjustified: fibres need not be connected and may not be contractible within a planar embedding. The witness with several disconnected copies of K4 and additional even components deliberately includes disconnected fibres.

## Formalization boundary

The new argument is formalized in Lean using an endpoint-pair presentation of finite loopless graphs; simple graphs are a special case. The graph-theoretic paper explicitly invokes the classical, published equivalence of planarity and solvability of the switch system. There is no Lean axiom declaration standing in for this equivalence. This is not a new Lean proof of Hanani–Tutte.
