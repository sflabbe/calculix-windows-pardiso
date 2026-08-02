#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXE="${CCX_EXE:-$REPO_ROOT/build/CalculiX/src/ccx_pardiso.exe}"
TEST_DIR="$REPO_ROOT/build/smoke-test"
THREADS="${CCX_THREADS:-8}"
: "${MKLROOT:=/c/Program Files (x86)/Intel/oneAPI/mkl/latest}"

[[ -f "$EXE" ]] || { echo "ERROR: executable not found: $EXE" >&2; exit 1; }

TBB_DLL="$(find '/c/Program Files (x86)/Intel/oneAPI' -type f -iname 'tbb12.dll' 2>/dev/null | head -1 || true)"
[[ -n "$TBB_DLL" ]] || { echo "ERROR: tbb12.dll not found." >&2; exit 1; }

mkdir -p "$TEST_DIR"
cp -f "$REPO_ROOT/examples/pardiso_smoke.inp" "$TEST_DIR/pardiso_smoke.inp"
cd "$TEST_DIR"
rm -f pardiso_smoke.{dat,frd,sta,cvg,12d,log}

export PATH="$(dirname "$TBB_DLL"):$MKLROOT/bin:/ucrt64/bin:$PATH"
export MKL_THREADING_LAYER=TBB
export OMP_NUM_THREADS="$THREADS"
export CCX_NPROC_EQUATION_SOLVER="$THREADS"
export CCX_NPROC_STIFFNESS="$THREADS"
export CCX_NPROC_RESULTS="$THREADS"

set -o pipefail
set +e
"$EXE" -i pardiso_smoke 2>&1 | tee pardiso_smoke.log
rc=${PIPESTATUS[0]}
set -e

echo "exit=$rc"
[[ "$rc" -eq 0 ]] || exit "$rc"

grep -q 'Factoring the system of equations using the symmetric pardiso solver' pardiso_smoke.log
grep -q "number of threads = $THREADS" pardiso_smoke.log
grep -q 'Job finished' pardiso_smoke.log
[[ -s pardiso_smoke.frd ]]
[[ -s pardiso_smoke.sta ]]

echo "SMOKE TEST PASSED with $THREADS threads."
