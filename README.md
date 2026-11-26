# Independent verification of the Riemann hypothesis in Lean

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24567444.svg)](https://doi.org/10.5281/zenodo.24567444)

**Francesco Antonio De Luca**  
Independent Researcher, Italy · Sole author of this independent verification

On 25 November 2026, two kernels accepted the exported proof of `clayRiemann` from the original Alpöge–Claude formalization. Nanoda checked the solution export. A separate driver matched it to the reference statement, checked its permitted axioms and replayed the solution in Lean’s default kernel. The most direct way to inspect this result is to follow the **statement**, the **proof that connects it to Mathlib**, and the **two kernel outcomes**. [Verification report](VERIFICATION.md) · [Run log](evidence/resume.log) · [Replay verdict](evidence/compare-replay.log)

| Target | Independent Rust kernel | Lean default kernel | Transitive axioms |
|---|---|---|---|
| One theorem about the zeros of ζ | ✓ Nanoda exited 0 | ✓ Solution accepted | `propext`, `Classical.choice`, `Quot.sound` |

**Original proof.** Levent Alpöge released the source on 20 November 2026 and described Claude’s role in its discovery and formalization. De Luca’s contribution is the independent verification documented here. The input is the original fourteen-part distribution. [Alpöge’s announcement](https://alpo.ge/remark.pdf) · [Release v1.0.0](https://github.com/francescoantoniodeluca/riemann-hypothesis-independent-verification/releases/tag/v1.0.0)

## What statement did the kernels check?

> Every nontrivial zero of the Riemann zeta function has real part one half.

`ClayAudit.Statement` ranges over **all** complex numbers. It excludes the pole at 1 and the trivial zeros −2, −4, … . For every remaining zero it requires Re(s) = ½. Mathlib expresses the same exclusion by saying that *there exists no* natural-number index identifying a trivial zero. The historical equivalence converts between that form and *for every index, the values differ*. Its two directions construct or unpack a witness and reorder the hypotheses. [Bombieri’s problem statement, § I](https://www.claymath.org/wp-content/uploads/2022/05/riemann.pdf) · [Historical Lean source](verification/ClayStatement.lean) · [Pinned Mathlib definition](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/NumberTheory/LSeries/RiemannZeta.lean)

```mermaid
flowchart TB
    S["ClayAudit.Statement · classical formulation"]
    M["Mathlib · RiemannHypothesis"]
    S <-->|"matchesMathlib"| M
    S --> C["ClayChallenge · expected type"]
    U["Original Main · riemannHypothesis"] -->|"has type"| M
    U -->|"matchesMathlib.mpr"| B["ClayBridge · proof of clayRiemann"]
```

The reference challenge uses a placeholder to specify the expected type. Only the solution supplies the proof that goes to the kernels. In the compiled statement module, Lean prints the equivalence proof and reports the upstream proof name `riemannHypothesis` as unknown. The statement, Mathlib’s proposition, the equivalence and the final theorem all report the three axioms listed above. [Challenge](verification/ClayChallenge.lean) · [Solution bridge](verification/ClayBridge.lean) · [Statement inspection](evidence/statement-inspection.log) · [Final axiom output](evidence/axioms.log)

## How the verification ran

```mermaid
flowchart TB
    A["14 source parts · SHA-256 checked"] --> B["Lean 4.33.1 build · pinned Mathlib"]
    B --> C["ClayChallenge export"]
    B --> S["ClayBridge solution export"]
    S --> N["Nanoda · strict axiom allowlist"]
    C --> D["Comparator driver · parse both exports"]
    S --> D
    D --> M["Compare statements and check axioms"]
    M --> K["Lean default kernel · replay solution"]
    N --> R["Recorded outcomes"]
    K --> R
```

The diagram shows data dependencies. The resumed run wrote both exports to disk, ran Nanoda, then invoked Comparator’s functions through the file-based driver. Nanoda’s captured output was empty; its GNU time record and the launcher both record exit 0. The Lean driver emitted a separate acceptance message. Both kernels consumed the same solution bytes and share the exporter as a trust boundary. [Driver source](verification/CheckFile.lean) · [Nanoda settings](verification/nanoda.json) · [Original timing and exit records](evidence/run-records.txt.gz)

### Timeline of the historical run

| Date and milestone (UTC, 2026) | Measured wall time | Outcome |
|---|---:|---|
| 20 Nov · original source released | — | Fourteen parts identify the input. The first local launcher later exited 1. |
| 22 Nov 11:54:26 · verification resumed | — | Socket probes returned EPERM. Previously built modules were reused. |
| 22 Nov 11:54:27 · challenge export started | 10.32 s | Reference export written. |
| 22 Nov 11:54:37 · solution export started | 17 h 16 min 20 s | Solution export written. |
| 23 Nov 05:11:30 · Nanoda phase logged | 4 h 41 min 54 s | Independent kernel exited 0. |
| After Nanoda · file-based Lean driver | 42 h 03 min 06 s | Comparison, axiom check and default-kernel replay together exited 0. |
| 25 Nov 04:05:26 · resumed procedure finished | — | Launcher exited 0. |

UTC milestones come from the launcher; elapsed times come from the four GNU time reports. The release gives no separate wall time for the Lean replay inside the driver or for the initial build alone. The first build reported that systemd could not activate its requested network namespace. The resumed socket checks apply to the resumed environment. [Milestone log](evidence/resume.log) · [Timing records](evidence/run-records.txt.gz) · [Scope and isolation limits](VERIFICATION.md)

## How this fits the public verification record

Selected primary reports for the **20 November source distribution**, reviewed 26 November 2026. The five-target campaigns include RH and related statements for Dirichlet L-functions. Academic affiliations and computing facilities identify who reported a run or where it ran. Each row cites its operator’s evidence. “Unreported” means the cited record supplies no result for that check.

| Verification | Statement and axioms | Kernel evidence | Scope or limit |
|---|---|---|---|
| **Francesco Antonio De Luca** · Independent Researcher, Italy | One Clay-form RH target; explicit equivalence with Mathlib inspected in a module that cannot refer to the upstream proof; three axioms | Nanoda accepted the solution; default Lean kernel accepted it after statement and axiom checks | Publishes both historical entry modules, the equivalence, its compiled inspection and the two export identities. First-build network isolation remains unverified. [Report](VERIFICATION.md) |
| **Andrew Sutherland** · MIT | Five targets matched to a challenge; axiom lists published | All 175,187 modules replayed; default and paranoid Lean kernels, Nanoda and other checkers reported acceptance | Independent sandbox rebuild reproduced the five-target export byte for byte. [Verification files and dated logs](https://math.mit.edu/~drew/grh/) |
| **Michael Rubinstein** · University of Waterloo | Five statements read against Mathlib; axiom output for each | All 175,187 modules replayed; Nanoda checked 1,484,729 declarations | Publishes a module checklist and a dependency walk. A Comparator verdict is unreported on the original-edition checklist. [Checklist](https://mrubinst.github.io/grh-lean-verification/) · [University project page](https://www.math.uwaterloo.ca/~mrubinst/alpoge_claude_grh/) |
| **Aapo Lipponen** · LUMI supercomputer | Five targets; traversal of compiled terms counted 1,478,243 reachable constants under the stated counting rule | All modules compiled in network-isolated processes. Module replay was cancelled; no second-kernel run by this team. | Provides per-module build records and a dependency table. [LUMI run report](https://github.com/aapolipponen/rh-lean-check-lumi) |
| **Elliot Arledge** | Five statement pins and axiom checks against upstream Mathlib | Direct stock-Lean build and independent Nanoda acceptance on a separately generated export | Publishes the binary, module-manifest and stream digests. The compile was unsandboxed. [Verification receipts](https://github.com/Infatoshi/rh-verification-receipts) |
| **Hertaspace verification project** | Five statements matched with con-leche; a Mathlib-only challenge reproduced the reference declarations | Nanoda, con-leche, con-ron and Lean checks reported acceptance | Its standalone Comparator run was interrupted by memory exhaustion. The project records the other checks individually. [Methods and results](https://github.com/Hertaspace/alpoge-rh-lean-verification) |
| **Helios reading project** | Rebuilt a five-statement reference and traced the three axioms from each proof | Recorded verified-mode con-leche comparison and a separate NanoDA run on the canonical inputs | The ledger distinguishes checks performed on Helios from other operators’ receipts. [Project ledger, own runs](https://nasqret.github.io/riemann-rev/book/verification.html) |
| **Simon DeDeo** | Statement and axiom results unreported in the cited receipt | Lean 4.33.1 module replay recorded 175,187 passes, zero failures and zero crashes | The machine-readable receipt establishes module coverage. [Replay receipt](https://photos.proofsandreasons.io/wright/alp-replay.json) |

**What this release adds.** A reader can follow one classical assertion across three small historical Lean files, inspect both directions of its equivalence in the compiled environment, then connect that named theorem to a specific solution export and two recorded kernel outcomes. The broader five-target audits above answer complementary questions about the rest of the original distribution. Reports on the later compact edition concern a different input. [Historical statement](verification/ClayStatement.lean) · [Compiled inspection](evidence/statement-inspection.log) · [Artifact certificate](certificate.json)

## Artifact identity and reproduction

| Artifact | Bytes | SHA-256 prefix | Basis |
|---|---:|---|---|
| Original source archive | 239,275,554 | `9631b4f020199e58` | Checked during the run; also published by Sutherland and Rubinstein. |
| Original compiled entry module, `Main.olean` | 7,872 | `9146dfb4148e24d2` | Rehashed during release preparation; matches their published module digest. |
| Historical challenge export | 347,315,631 | `145940c70aa4bacd` | Recorded during the resumed run. |
| Historical solution export | 61,569,137,843 | `79410a343eb448b4` | Recorded during the resumed run. |

Use the full digests for comparisons. The certificate also pins Lean, Mathlib, Lake, Comparator, lean4export, Nanoda and Landrun. The statement inventory maps the 4,654 imported external modules to pinned source paths. [Certificate](certificate.json) · [Historical export checksums](evidence/exports.sha256) · [Dependency inventory](evidence/statement-dependencies.tsv.gz) · [Sutherland’s fingerprints](https://math.mit.edu/~drew/grh/)

1. **Verify the published evidence.** Download the v1.0.0 ZIP. Its SHA-256 is `2d896cfdcd727bede3e27080d5b0a3f5d82b70c95e65b5a2568f1f2ef18e5c49`. After extraction, run `sha256sum -c SHA256SUMS` **inside the release directory**. The manifest covers the other 25 files, including the README shipped with v1.0.0. [Release and ZIP](https://github.com/francescoantoniodeluca/riemann-hypothesis-independent-verification/releases/tag/v1.0.0)
2. **Replay the historical checks.** With the two external NDJSON files, verify their full hashes, use the recorded Nanoda configuration, then run the Lean driver against the same pair. The unsigned certificate records the reported result. [Replay procedure](REPRODUCE.md)
3. **Rebuild from public sources.** The separate recipe checks the upstream declaration `riemannHypothesis`. Its export roots differ from the historical `clayRiemann` pair. The helper was syntax-checked during release preparation; a full run of that recipe is unreported. [Build instructions](REPRODUCE.md) · [Script](verification/public-rh.sh)

## Authorship and AI assistance

**Francesco Antonio De Luca — Independent Researcher, Italy** is the sole author of this independent verification. Alpöge describes Claude’s role in the original proof. OpenAI Codex assisted De Luca with evidence collection, inspection of source and logs, integrity checks and preparation of the English documentation. The kernel verdicts are attributable to the recorded checker executions. The scientific scope is formal verification of the stated target; peer review and institutional recognition are separate processes. [Attribution and licenses](ATTRIBUTION.md) · [Original announcement](https://alpo.ge/remark.pdf)

## Cite this verification

De Luca, F.A. (2026) “Independent Verification of the Alpöge–Claude Lean Proof of the Riemann Hypothesis”. Zenodo. Available at: [https://doi.org/10.5281/zenodo.24567444](https://doi.org/10.5281/zenodo.24567444).

[Zenodo record](https://zenodo.org/records/24567444) · [Official BibTeX](https://zenodo.org/records/24567444/export/bibtex) · [Citation metadata](CITATION.cff)
