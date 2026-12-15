# Verification scope

A weak oddomorphism from a finite planar graph has a planar target. Grouping vertices into consecutive fibres in convex drawings preserves the crossing parity of every lift of an independent edge pair. The local incidence conditions then transfer a solution of the strong Hanani–Tutte switch system. This is an alternative proof of a known theorem, not a solution to the one-vortex question.

Lean 4.33.1 checks the finite crossing-switch transfer and restriction to a witness subgraph. Five axiom reports use only standard axioms. The equivalence of the switch equations with drawing planarity is a cited theorem, not re-formalized. The Python replay checks 288 systems and 36,576 lift pairs.

- Lean 4.33.1 with Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`.
  The main module and a separate probe module both passed with warnings
  treated as errors. The reported axioms are `propext`, `Classical.choice`
  and `Quot.sound`. [Transcript](lean/build.log).
- The standard-library Python replay matches [the saved output](verify.log).
  These finite checks do not replace the universal proof.
- [Version 1.0.0](paper.json) is an independent, AI-assisted preprint.
  The [internal review](REVIEW.md) is not external peer review.
