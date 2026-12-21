#!/usr/bin/env bash
# Compila um mod Geode para Android ARM64 e valida o pacote .geode.
#
# Uso: build-system/geode.sh PROJETO [--out DIR] [--dep ARQUIVO.geode]... [-- args do cmake]
#   --dep  pacote de um mod do qual este depende (extraído em <build>/geode-deps)
# Requer GEODE_SDK (ou ~/.geode/sdk) com o loader em bin/<versão>.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib/common.sh"

SRC='' OUT='' DEPS=() EXTRA=()
while (($#)); do case $1 in
  --out) OUT=${2:?}; shift 2 ;; --dep) DEPS+=("${2:?}"); shift 2 ;; --) shift; EXTRA=("$@"); break ;;
  -h|--help) sed -n '4,6p' "${BASH_SOURCE[0]}"; exit 0 ;; -*) die "opção desconhecida: $1" ;; *) SRC=$1; shift ;;
esac; done
[[ -f $SRC/mod.json ]] || die "informe uma pasta com mod.json"
need cmake; need ninja; need geode "scripts/install/geode.sh"; need python3; need unzip
GEODE_SDK="$(geode_sdk)" || die "Geode SDK não encontrado: scripts/install/geode.sh"; export GEODE_SDK
NDK="$(android_ndk)" || die "NDK não encontrado: scripts/install/android-sdk.sh --ndk"
OUT="${OUT:-$SRC/build/android64}"

want="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["geode"])' "$SRC/mod.json")"
got="$(<"$GEODE_SDK/VERSION")"
[[ $want == "$got" ]] || warn "mod.json pede Geode $want, mas o SDK é $got"

mkdir -p "$OUT"
for d in "${DEPS[@]}"; do
  id="$(unzip -p "$d" mod.json | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')"
  [[ $id =~ ^[A-Za-z0-9_.-]+$ ]] || die "id inválido em $d"
  mkdir -p "$OUT/geode-deps/$id"; unzip -qo "$d" -d "$OUT/geode-deps/$id"
  echo '{"required": true}' > "$OUT/geode-deps/$id/geode-dep-options.json"
done

cmake -S "$SRC" -B "$OUT" -G Ninja -DCMAKE_BUILD_TYPE=Release \
  "-DCMAKE_TOOLCHAIN_FILE=$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-23 -DGEODE_DONT_INSTALL_MODS=ON "${EXTRA[@]}"
cmake --build "$OUT" --parallel
pkg="$(find "$OUT" -maxdepth 1 -name '*.geode' | head -n1)"
[[ -n $pkg ]] || die "o build terminou sem gerar .geode"
"$LZ_ROOT/build-system/verify-artifact.sh" "$pkg"
