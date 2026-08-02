#!/usr/bin/env bash
set -euo pipefail

if [[ "${MSYSTEM:-}" != "UCRT64" ]]; then
  echo "ERROR: abre la terminal 'MSYS2 UCRT64'. MSYSTEM=${MSYSTEM:-unset}" >&2
  exit 1
fi

pacman -S --needed --noconfirm \
  base-devel \
  git \
  perl \
  mingw-w64-ucrt-x86_64-toolchain \
  mingw-w64-ucrt-x86_64-openblas \
  mingw-w64-ucrt-x86_64-arpack \
  mingw-w64-ucrt-x86_64-winpthreads \
  mingw-w64-ucrt-x86_64-ntldd

echo
echo "Paquetes instalados. Versiones:"
gcc --version | head -1
gfortran --version | head -1
make --version | head -1
ar --version | head -1
