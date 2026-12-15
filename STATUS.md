STATUS: SOLVED

The target is the request for a graph-theoretic proof in §7 of Neuen and Seppelt, LICS 2026, not the already-known truth of Lemma 2.7(a) or the separate one-vortex question.

- **Proof:** Planarity is preserved by weak oddomorphisms. Consecutive vertex fibres preserve alternation of independent chord pairs; two mod-2 incidence identities transfer the strong Hanani–Tutte switch system.
- **Lean 4 / Mathlib:** The universal crossing-switch transfer and weak-witness restriction passed under the sprint lock, with zero errors, zero incomplete declarations, and only `propext`, `Classical.choice`, and `Quot.sound` in five axiom reports. The paper cites the classical equivalence with drawing planarity rather than formalizing Hanani–Tutte itself.
- **Exact replay:** 288 crossing systems and 36,576 lifted-edge pair checks passed. Both failed-hypothesis tests and both complete obstruction replays passed.
- **Package:** The three-page PDF was rendered and inspected; recompilation produced identical bytes. No remote publication or email was performed.
