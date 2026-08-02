#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXE="${CCX_EXE:-$REPO_ROOT/build/CalculiX/src/ccx_pardiso.exe}"
DIST="$REPO_ROOT/dist/ccx-pardiso-windows"
: "${MKLROOT:=/c/Program Files (x86)/Intel/oneAPI/mkl/latest}"

[[ -f "$EXE" ]] || { echo "ERROR: executable not found: $EXE" >&2; exit 1; }
command -v ntldd >/dev/null 2>&1 || { echo "ERROR: install mingw-w64-ucrt-x86_64-ntldd" >&2; exit 1; }

rm -rf "$DIST"
mkdir -p "$DIST"
cp -f "$EXE" "$DIST/ccx_pardiso.exe"
cp -f "$REPO_ROOT/launchers/ccx-pardiso-tbb.cmd" "$DIST/"
cp -f "$REPO_ROOT/launchers/ccx-pardiso-sequential.cmd" "$DIST/"
cp -f "$REPO_ROOT/LICENSE" "$DIST/LICENSE-build-scripts.txt"

# Copy recursively resolved MinGW DLL dependencies. Ignore Windows system DLLs.
while IFS= read -r dll; do
  [[ -f "$dll" ]] || continue
  case "$dll" in
    /c/WINDOWS/*|/c/Windows/*) continue ;;
  esac
  cp -f "$dll" "$DIST/"
done < <(
  ntldd -R "$EXE" 2>/dev/null \
    | sed -nE 's/^[[:space:]]*[^=]+=>[[:space:]]+([^[:space:]].*\.dll)[[:space:]]+\(.*/\1/p' \
    | sed 's#\\#/#g; s#^C:#/c#; s#^c:#/c#' \
    | sort -u
)

# oneMKL loads these dynamically, so they may not appear in ntldd(EXE).
for dll in \
  "$MKLROOT/bin/mkl_rt.3.dll" \
  "$MKLROOT/bin/mkl_core.3.dll" \
  "$MKLROOT/bin/mkl_tbb_thread.3.dll" \
  "$MKLROOT/bin/mkl_sequential.3.dll"; do
  [[ -f "$dll" ]] || { echo "ERROR: missing $dll" >&2; exit 1; }
  cp -f "$dll" "$DIST/"
done

TBB_DLL="$(find '/c/Program Files (x86)/Intel/oneAPI' -type f -iname 'tbb12.dll' 2>/dev/null | head -1 || true)"
[[ -n "$TBB_DLL" ]] || { echo "ERROR: tbb12.dll not found." >&2; exit 1; }
cp -f "$TBB_DLL" "$DIST/"

cat > "$DIST/README.txt" <<'TXT'
CalculiX native Windows build with Intel oneMKL PARDISO.

Run:
  ccx-pardiso-tbb.cmd -i model_basename

Do not include .inp in model_basename.
Set CCX_THREADS before launching to override the default 8 threads.
TXT

echo "Portable runtime created at: $DIST"
ls -lh "$DIST"
