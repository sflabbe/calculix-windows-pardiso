#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_ROOT="$REPO_ROOT/build"
SOURCE_DIR="$BUILD_ROOT/CalculiX"
LOG_DIR="$BUILD_ROOT/logs"
MAKEFILE_SOURCE="$BUILD_ROOT/Makefile.ucrt-pardiso"

CALCULIX_REPO="${CALCULIX_REPO:-https://github.com/Dhondtguido/CalculiX.git}"
CALCULIX_REF="${CALCULIX_REF:-d35c3174ec650be3a211d53faa7664d889b6e0f4}"
JOBS="${JOBS:-$(nproc)}"
: "${MKLROOT:=/c/Program Files (x86)/Intel/oneAPI/mkl/latest}"

export MKLROOT

if [[ "${MSYSTEM:-}" != "UCRT64" ]]; then
  echo "ERROR: abre MSYS2 UCRT64. MSYSTEM=${MSYSTEM:-unset}" >&2
  exit 1
fi

bash "$REPO_ROOT/scripts/check-environment.sh"
mkdir -p "$BUILD_ROOT" "$LOG_DIR"

if [[ ! -d "$SOURCE_DIR/.git" ]]; then
  git clone "$CALCULIX_REPO" "$SOURCE_DIR"
fi

git -C "$SOURCE_DIR" fetch --all --tags --prune
git -C "$SOURCE_DIR" checkout --force "$CALCULIX_REF"

actual_ref="$(git -C "$SOURCE_DIR" rev-parse HEAD)"
echo "CalculiX commit: $actual_ref"

cd "$SOURCE_DIR/src"

# GCC 16's modern omp_lib.h produces a large error cascade in this legacy
# fixed-form source. In the tested commit inclusion.f does not use any OpenMP
# symbol; removing this dead include is sufficient and idempotent.
if grep -q "include 'omp_lib\.h'" inclusion.f; then
  cp -f inclusion.f inclusion.f.before-omp-fix
  sed -i "/include 'omp_lib\.h'/d" inclusion.f
  echo "Applied inclusion.f dead omp_lib.h include removal."
else
  echo "inclusion.f patch already applied or no longer required."
fi

cp -f "$MAKEFILE_SOURCE" Makefile.ucrt-pardiso

make -f Makefile.ucrt-pardiso clean
set -o pipefail
make -f Makefile.ucrt-pardiso -j"$JOBS" 2>&1 | tee "$LOG_DIR/build-ucrt-pardiso.log"

EXE="$SOURCE_DIR/src/ccx_pardiso.exe"
[[ -f "$EXE" ]] || { echo "ERROR: executable not created: $EXE" >&2; exit 1; }

echo
ls -lh "$EXE"

echo "\nDirect DLL imports:"
objdump -p "$EXE" | grep 'DLL Name' || true

if objdump -p "$EXE" | grep -qiE 'msys-2\.0\.dll|cygwin1\.dll'; then
  echo "ERROR: executable is not clean native UCRT64." >&2
  exit 1
fi

if ! objdump -p "$EXE" | grep -qi 'mkl_rt\.3\.dll'; then
  echo "ERROR: mkl_rt.3.dll import not found." >&2
  exit 1
fi

if ! strings "$EXE" | grep -qi 'pardiso solver'; then
  echo "ERROR: PARDISO messages not found in executable." >&2
  exit 1
fi

echo "\nVersion check (exit 201 is intentional):"
set +e
PATH="$MKLROOT/bin:/ucrt64/bin:$PATH" "$EXE" -v
version_rc=$?
set -e
echo "version exit=$version_rc"

if [[ "$version_rc" -ne 201 ]]; then
  echo "WARNING: expected version exit code 201, got $version_rc."
fi

echo "\nBUILD PASSED: $EXE"
