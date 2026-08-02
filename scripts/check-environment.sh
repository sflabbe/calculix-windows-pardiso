#!/usr/bin/env bash
set -euo pipefail

: "${MKLROOT:=/c/Program Files (x86)/Intel/oneAPI/mkl/latest}"

missing=0

check_cmd() {
  local cmd="$1"
  if command -v "$cmd" >/dev/null 2>&1; then
    printf 'OK      command: %s -> %s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf 'MISSING command: %s\n' "$cmd"
    missing=1
  fi
}

check_file() {
  local file="$1"
  if [[ -f "$file" ]]; then
    printf 'OK      file: %s\n' "$file"
  else
    printf 'MISSING file: %s\n' "$file"
    missing=1
  fi
}

if [[ "${MSYSTEM:-}" == "UCRT64" ]]; then
  echo "OK      MSYSTEM=UCRT64"
else
  echo "MISSING/WRONG MSYSTEM=${MSYSTEM:-unset}; abre MSYS2 UCRT64"
  missing=1
fi

for cmd in gcc gfortran make ar ranlib git perl objdump strings ntldd; do
  check_cmd "$cmd"
done

check_file /ucrt64/lib/libarpack.a
check_file /ucrt64/lib/libopenblas.a
check_file "$MKLROOT/include/mkl.h"
check_file "$MKLROOT/include/mkl_service.h"
check_file "$MKLROOT/lib/mkl_rt.lib"
check_file "$MKLROOT/bin/mkl_rt.3.dll"

printf '\nMKLROOT=%s\n' "$MKLROOT"

if (( missing )); then
  echo "\nEnvironment check FAILED." >&2
  exit 1
fi

echo "\nEnvironment check PASSED."
