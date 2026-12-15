# Lane 41 — A graph-theoretic proof of oddomorphism planarity preservation

**Version of record:** Daniel Neuen and Tim Seppelt, *Distinguishing Graphs by Counting Homomorphisms from Sparse Graphs*, 41st Annual Symposium on Logic in Computer Science (LICS 2026), LIPIcs 380, article 75, [DOI 10.4230/LIPIcs.LICS.2026.75](https://doi.org/10.4230/LIPIcs.LICS.2026.75). Section 7, [published PDF p. 75:24](https://drops.dagstuhl.de/storage/00lipics/lipics-vol380-lics2026/LIPIcs.LICS.2026.75/LIPIcs.LICS.2026.75.pdf#page=24), explicitly requests an alternative proof.

**Verbatim operative clause:** “it may be helpful to obtain a purely graph-theoretic proof of Lemma 2.7a”.

**Lemma 2.7(a), [p. 75:10](https://drops.dagstuhl.de/storage/00lipics/lipics-vol380-lics2026/LIPIcs.LICS.2026.75/LIPIcs.LICS.2026.75.pdf#page=10), verbatim:** “If `F` is planar, then `G` is planar.” The lemma quantifies over every weak oddomorphism φ: F → G as defined in Definition 2.3. Typographic formatting only is normalized in the quotes.

**Scope.** The theorem already has a proof via quantum isomorphisms. The open deliverable is a proof using graph theory instead, not a new truth value for the lemma, nor the adjacent one-vortex question. Use ordinary finite simple graphs, not a restricted target or a strengthened map. Classical graph drawing and the strong Hanani–Tutte theorem are allowed; quantum/ operator-algebraic machinery is not.

**Admission checks.** Checked the sprint exclusion index (SHA-256 `253bda925061329f34528b3acad86a63128623c6f1d5cc00c354375db7138bc6`) and sibling target records, with no match. Searches for oddomorphisms, planarity, and Hanani–Tutte found Roberson's antecedent proof and references to the open proof route, but no prior graph-theoretic proof. The later dense Weisfeiler–Leman paper resolves the neighboring cliquewidth question; it does not supply the selected proof.

**Source fingerprint.** The checked LIPIcs PDF has SHA-256 `1971dca9cb2c00d6f3be7737b8184b6af89446cf25945752f390b1c10ee7462d`.
