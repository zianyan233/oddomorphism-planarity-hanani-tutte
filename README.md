# Why weak oddomorphisms preserve planarity

An independent research note answering the request in §7 of Neuen and Seppelt's [LICS 2026 paper](https://doi.org/10.4230/LIPIcs.LICS.2026.75) for a graph-theoretic proof of Lemma 2.7(a). The planarity theorem itself was already known; this is an alternative proof based on crossing switches, without quantum isomorphism.

Put each vertex fibre in a consecutive block in a convex drawing of the source. Every pair of independent target edges lifts to an odd number of source pairs with the same crossing parity. Oddomorphism incidence parities then transfer the source Hanani–Tutte switch solution to the target.

| Artifact | Contents |
| --- | --- |
| [TARGET.md](TARGET.md) | Exact published request and scope |
| [Paper (PDF)](paper/main.pdf) · [TeX](paper/main.tex) | Full mathematical proof |
| [Review](REVIEW.md) | Assumptions, adversarial checks and boundaries |
| [Lean 4 / Mathlib](lean/ParityPlanarity.lean) · [Build log](lean/build.log) | Universal crossing-switch transfer and subgraph restriction |
| [Exact verifier](verification/check.py) · [Replay log](verify.log) | Independent finite checks and failed-hypothesis witnesses |

## Reproduce

```sh
python3 -I verification/check.py
./lean/check.sh
./paper/build.sh
```

The Lean script uses the pinned Mathlib revision and the shared sprint build lock. On a cold checkout, run `(cd lean && python3 with-lock.py lake exe cache get)` before replay, or provide `MATHLIB_CHECKOUT` pointing at an already built checkout of the pinned commit. The build does not need any untracked source files. To regenerate the PDF, put `pdflatex` on `PATH`.

The Lean planarity predicate is solvability of the finite crossing-switch equations for any convex order. The standard equivalence with drawing planarity (strong Hanani–Tutte in Schaefer's switch formulation) is cited in the paper, not formalized in the Lean project. The Python checks are regression evidence, not a substitute for the universal argument. The neighboring one-vortex question is not answered here.
