#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
base="$PWD"
if [[ "${MSYSTEM:-}" != UCRT64 ]]; then echo "Abra o terminal MSYS2 UCRT64."; exit 1; fi
pacman -S --needed git mingw-w64-ucrt-x86_64-{gcc,binutils,meson,ninja,glslang,pkgconf}
work=$(mktemp -d "$base/build-XXXXXX")
git -c core.autocrlf=false clone --branch v3.2.1 --depth 1 --recursive https://github.com/doitsujin/dxvk.git "$work/source"
cd "$work/source"
git apply --check "$base/ets2.patch"
git apply "$base/ets2.patch"
git diff --check
[[ "$(tr -d '\r' < src/dxvk/dxvk_memory.cpp | git hash-object --stdin)" == "7c56573beaaacee22cdd0290611c00e4c1cb67a2" ]] || { echo "Fonte T9 divergente"; exit 1; }
meson setup out --buildtype release --strip --prefix "$(cygpath -m "$work/install")" -Denable_d3d8=false -Denable_d3d9=false -Denable_d3d10=false
meson compile -C out -j 4
meson install -C out --skip-subprojects --no-rebuild
mkdir "$work/x64"
for dll in d3d11 dxgi; do
  file=$(find "$work/install" -iname "$dll.dll" -print -quit)
  objdump -f "$file" | grep -q 'pei-x86-64'
  cp "$file" "$work/x64/$dll.dll"
done
if grep -aFq 'ETS2-T8' "$work/x64/d3d11.dll"; then echo "DLL com diagnóstico T8"; exit 1; fi
cd "$work/x64"
sha256sum *.dll | tee SHA256SUMS
sha256sum -c SHA256SUMS
echo "DXVK 3.2.1 ETS2-T9 Release x64"
cygpath -w "$PWD"
