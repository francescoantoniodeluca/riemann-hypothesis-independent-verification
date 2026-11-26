#!/usr/bin/env bash
# Run in a disposable, independently isolated build environment.
set -euo pipefail
if [ "$#" -ne 4 ]; then
  echo "Usage: public-rh.sh ORIGINAL_LEAN_DIR COMPARATOR_DIR NANODA_BIN NEW_OUTPUT_DIR" >&2
  exit 2
fi
src=$(realpath "$1")
cmp=$(realpath "$2")
nanoda=$(realpath "$3")
out=$(realpath -m "$4")
kit=$(cd "$(dirname "$0")" && pwd)
export ELAN_TOOLCHAIN=leanprover/lean4:v4.33.1
unset LEAN_PATH
test "$(lean --githash)" = 819816b2e0a3bf405af45ae5c7af2491d8f5bee6
test "$(git -C "$cmp" rev-parse HEAD)" = 3927ad383f208ae977c340a91c48ac9b497d2097
ex="$cmp/.lake/packages/lean4export"
test "$(git -C "$ex" rev-parse HEAD)" = 15f6055e299ad5b89345e533cc2192f4cc00f659
exporter="$ex/.lake/build/bin/lean4export"
test -x "$exporter"
test -x "$nanoda"
mkdir -m 700 "$out"
cd "$src"
test "$(git -C .lake/packages/mathlib rev-parse HEAD)" = 0df444a360eaa60ab8c11dca51a86af692955474
lake build Main > "$out/build.log" 2>&1
# The placeholder is confined to the reference statement.
cat > "$out/PublicRH.lean" <<'LEAN'
import Mathlib.NumberTheory.LSeries.RiemannZeta
theorem riemannHypothesis : RiemannHypothesis := by sorry
LEAN
lake env lean --root="$out" -o "$out/PublicRH.olean" "$out/PublicRH.lean"
roots=(Nat String String.mk Char Quot Quot.mk Quot.lift Quot.ind riemannHypothesis
  propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd
  Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft
  Nat.shiftRight String.ofList Char.ofNat List eagerReduce)
for pair in 'PublicRH challenge' 'Main solution'; do
  read -r module stem <<< "$pair"
  lake env bash -c 'export LEAN_PATH="$1:$LEAN_PATH"; shift; exec "$@"' bash \
    "$out" "$exporter" "$module" -- "${roots[@]}" > "$out/$stem.partial"
  test -s "$out/$stem.partial"
  mv "$out/$stem.partial" "$out/$stem.ndjson"
done
python3 - "$kit/comparator.json" "$out/comparator.json" <<'PY'
import json, sys
with open(sys.argv[1]) as src:
    config = json.load(src)
config.update(challenge_module="PublicRH", solution_module="Main", theorem_names=["riemannHypothesis"])
with open(sys.argv[2], "x") as dest:
    json.dump(config, dest, indent=2)
PY
(cd "$out" && sha256sum challenge.ndjson solution.ndjson > exports.sha256)
"$nanoda" "$kit/nanoda.json" < "$out/solution.ndjson" > "$out/nanoda.log" 2>&1
(cd "$cmp" && AUDIT_EXPORT_DIR="$out" lake env lean "$kit/CheckFile.lean") > "$out/replay.log" 2>&1
grep -Fxq 'Lean default kernel accepts the solution' "$out/replay.log"
printf '%s\n' 'Nanoda, statement comparison, axiom check and Lean replay succeeded.'
