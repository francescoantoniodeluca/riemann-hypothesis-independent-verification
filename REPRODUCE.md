# Reproducing the checks

Use a fresh Linux build environment. Keep the proof checkout and the Comparator checkout separate: both have a module called `Main`. Fetch and pin dependencies before entering the build sandbox. Use a disposable isolated environment, retain stdout, stderr and exit codes, and provision storage beyond the size of the build and exports. The historical solution export alone was 61,569,137,843 bytes.

## Prepare pinned inputs

In a fresh directory, obtain the 14 parts named by the author and verify their concatenation before extracting it. The tar digest identifies the bytes actually used. The Git commit and tree in the certificate are the original launcher's reference identifiers; the successful input check was against the archive. [Original distribution notice](https://alpo.ge/remark.pdf)

```bash
set -euo pipefail
for n in {01..14}; do
  curl -fL --output "lean.tar.gz.part$n" "https://alpo.ge/lean.tar.gz.part$n"
done
cat lean.tar.gz.part{01..14} > lean.tar.gz
echo '9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc  lean.tar.gz' | sha256sum -c -
tar -xzf lean.tar.gz
```

Use Elan’s `leanprover/lean4:v4.33.1` toolchain throughout, including for Comparator’s dependencies. The following setup commands assume Git, Elan, Rust/Cargo and the native build prerequisites are installed. Fetch the original Mathlib dependencies from the archive’s manifest. Preserve that manifest.

```bash
export ELAN_TOOLCHAIN=leanprover/lean4:v4.33.1
test "$(lean --githash)" = 819816b2e0a3bf405af45ae5c7af2491d8f5bee6
(cd lean && lake exe cache get)
git clone https://github.com/leanprover/comparator.git comparator
git -C comparator checkout --detach 3927ad383f208ae977c340a91c48ac9b497d2097
(cd comparator && lake build comparator && lake build lean4export/lean4export)
git clone https://github.com/ammkrn/nanoda_lib.git nanoda
git -C nanoda checkout --detach 0da9f98feadd3a0a2ef4b3dbcf52a298a6fef929
(cd nanoda && cargo build --release --locked --bin nanoda_bin)
```

## Rebuild and check the original declaration

Run the following inside the prepared environment. Set KIT to the absolute path of this release. The last argument must name a new output directory. The script compiles the original `Main`, builds a Mathlib-only reference statement, exports it and the original solution in separate processes, then requires Nanoda acceptance, statement and axiom matching, and Lean default-kernel acceptance. The reference placeholder supplies only the expected type. The exported solution comes from the original `Main`.

```bash
bash "$KIT/verification/public-rh.sh" lean comparator nanoda/target/release/nanoda_bin public-rh-output
```

This public-source procedure targets the upstream name `riemannHypothesis`. Its exports have different roots from the historical `clayRiemann` run and should receive their own hashes. The helper was syntax-checked during release preparation. The full public-source run has not been executed as part of this release.

## Replay the historical certificate

The two historical NDJSON files are external inputs. A reader with those bytes can reproduce the historical checks without rebuilding or re-exporting. Set EXPORTS to an absolute directory containing the files, CMP to the pinned Comparator checkout, and NANODA to the pinned checker binary. Use the pinned Lean toolchain above. In a fresh working directory:

```bash
set -euo pipefail
mkdir replay-input
cd replay-input
ln -s "$EXPORTS/challenge.ndjson" challenge.ndjson
ln -s "$EXPORTS/solution.ndjson" solution.ndjson
sha256sum -c "$KIT/evidence/exports.sha256"
cp "$KIT/verification/comparator.json" comparator.json
"$NANODA" "$KIT/verification/nanoda.json" < solution.ndjson
export AUDIT_EXPORT_DIR="$PWD"
(cd "$CMP" && lake env lean "$KIT/verification/CheckFile.lean")
```

The expected outputs are in the two checker logs and the run log. A checksum verifies byte identity. A successful kernel replay checks the proof. The three historical audit modules are included under `verification/`. A fresh generation requires the pinned external proof corpus and build tools. Byte-identical regeneration has not been tested in this publication pass. The certificate is an unsigned record of the observed run.

## Inspect the retained compiled statement

With the historical compiled library and its pinned dependencies on LEAN_PATH, run the following with Lean 4.33.1. The final query succeeds when the lowercase theorem is unavailable and prints the expected diagnostic.

```bash
lean --stdin <<'LEAN'
import ClayStatement
#check ClayAudit.Statement
#check ClayAudit.matchesMathlib
#print ClayAudit.matchesMathlib
#print axioms ClayAudit.Statement
#print axioms RiemannHypothesis
#print axioms ClayAudit.matchesMathlib
#check_failure riemannHypothesis
LEAN
```
