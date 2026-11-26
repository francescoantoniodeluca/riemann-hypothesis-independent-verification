# Independent verification of the original Alpöge–Claude Lean proof of the Riemann hypothesis

**Verification author:** Francesco Antonio De Luca  
**Affiliation:** Independent Researcher, Italy  
**Verification completed:** 25 November 2026, 04:05 UTC

Levent Alpöge released the original proof and described Claude’s contribution to its discovery and formalization. De Luca’s contribution is the independent execution and documentation of checks on the original release of 20 November 2026. [Original announcement](https://alpo.ge/remark.pdf)

In the recorded run, Nanoda accepted the exported solution. A file-based driver then compared the challenge and solution, checked the permitted axioms and replayed the solution in Lean’s default kernel. Lean reported exactly `propext`, `Classical.choice` and `Quot.sound` for the checked declaration. The scope is one formulation of the Riemann hypothesis, derived directly from the original declaration `riemannHypothesis`. [Verification report](VERIFICATION.md) · [Run log](evidence/resume.log) · [Kernel log](evidence/compare-replay.log) · [Axiom log](evidence/axioms.log)

The certificate identifies the original source archive, tool revisions, compiled entry module and both historical exports. Readers can check the integrity of this release with `sha256sum -c SHA256SUMS`. The reproduction guide includes a public-source procedure for checking the original declaration and a separate procedure for replaying the historical exports if available. [Certificate](certificate.json) · [Reproduction guide](REPRODUCE.md) · [Attribution, licenses and AI disclosure](ATTRIBUTION.md)
