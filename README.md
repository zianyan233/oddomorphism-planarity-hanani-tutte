# Why weak oddomorphisms preserve planarity: A proof by transporting crossing parities

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25554562.svg)](https://doi.org/10.5281/zenodo.25554562)

**Yuanhongde Wang** · Independent preprint · 15 December 2026

[Paper](paper/main.pdf) · [LaTeX](paper/main.tex) · [Problem source](TARGET.md) · [Internal review](REVIEW.md)

The graph-theoretic proof requested by [Neuen and Seppelt, LICS 2026, §7](https://drops.dagstuhl.de/storage/00lipics/lipics-vol380-lics2026/LIPIcs.LICS.2026.75/LIPIcs.LICS.2026.75.pdf#page=24) uses the classical
strong Hanani–Tutte theorem. The planarity implication was known from
[Roberson's quantum-isomorphism proof](https://arxiv.org/pdf/2206.10321v1#page=39).
The separate one-vortex question remains outside this result.

**Proof idea.** Place the vertices above each target vertex together in
one consecutive block in a convex drawing. Each pair of independent
target edges lifts to an odd number of edge pairs with the same crossing
parity. The local oddomorphism conditions give exactly the coefficients
needed to add up the source switches and obtain target switches.

## Verification

Lean 4.33.1 checks the finite crossing-switch transfer and restriction to a witness subgraph. Five axiom reports use only standard axioms. The equivalence of the switch equations with drawing planarity is a cited theorem, not re-formalized. The Python replay checks 288 systems and 36,576 lift pairs.

- [Lean proof](lean/ParityPlanarity.lean), [axiom probes](lean/Probe.lean), [recorded output](lean/build.log)
- [Exact Python checks](verification/check.py), [replay output](verify.log)
- [Verification scope](STATUS.md), [citation](CITATION.cff), [license](LICENSE)

From the repository root, check the distributed files and repeat the exact
finite tests with Python 3.10 or newer:

```sh
python3 -I -B verification/audit.py
```

This checks the saved Lean evidence without running Lean. For an independent
Lean replay, install Elan and Git, then run:

```sh
(cd lean && lake exe cache get)
sh lean/check.sh
```

The cache command is optional with the pinned dependencies already built.
To typeset the manuscript separately with pdfLaTeX, AMS packages, Latin
Modern and hyperref, run `sh paper/build.sh`. Check the distributed files
before rebuilding: a different TeX installation can change PDF bytes.

AI tools assisted with the mathematics, writing, formalization and internal checks. This preprint has not undergone external peer review.
