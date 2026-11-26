# Verification report

Francesco Antonio De Luca · Independent Researcher, Italy

## What the kernels checked

The original module `Main` declares `riemannHypothesis : RiemannHypothesis` using Mathlib’s definition. The historical solution used this theorem through an equivalence with the challenge statement: for every complex zero of the Riemann zeta function, excluding the pole at 1 and the trivial zeros −2, −4, …, the real part equals one half. The target was the single declaration `clayRiemann`. The challenge supplied its type with a placeholder. The solution supplied the proof. Comparing the types and separately checking the solution’s axioms and proof term are essential parts of the result. [Classical problem statement](https://www.claymath.org/wp-content/uploads/2022/05/riemann.pdf)

## Execution record

1. Fourteen published parts were concatenated and the resulting archive passed its SHA-256 check. The run used Lean 4.33.1 with Mathlib pinned in the manifest. The original module and the historical audit target were compiled. The retained `Main.olean` hashes to the value in the certificate, also reported independently by Sutherland. This comparison covers that one module. [Independent reference fingerprint](https://math.mit.edu/~drew/grh/)
2. The first launcher returned 1. The resumed procedure reused the compiled modules, exported challenge and solution to separate files, and recorded their hashes. Nanoda read the solution with strict rejection of unpermitted axioms and the Nat and String extensions enabled. It exited 0 after 4 h 41 min 54 s.
3. The supplied Lean driver parsed both exports, invoked Comparator’s statement comparison and axiom checks, then invoked its default-kernel replay. These steps together took 42 h 03 min 06 s and returned 0. The successful run used Comparator library functions through this driver. The resumed launcher also returned 0. [Driver](verification/CheckFile.lean) · [Checker configuration](verification/nanoda.json) · [Recorded outputs](evidence/compare-replay.log)
4. Lean separately reported the three axioms for the target. The result is relative to Lean’s type theory, the indicated constants and the identification of the formal statement with the classical one. [Axiom output](evidence/axioms.log)

## Scope and limitations

The first build requested a network namespace. The service reported that it could not activate it and continued. During the resumed phase, probes for IPv4, IPv6, Unix-domain and netlink datagram sockets returned EPERM. The resumed checks reused the first build’s modules. A fully isolated clean build would be a stronger provenance test. The two kernel checks also share the exporter, input declarations and interpretation of the formal statement.

The historical certificate describes the original 20 November source release and the local one-target exports. Other exports, subsequent source revisions and other authors’ checker runs have separate identities. This report makes no claim about peer review or institutional acceptance. The publication pass checked the retained records and small artifacts. Re-running the multi-day computation was outside this pass.
