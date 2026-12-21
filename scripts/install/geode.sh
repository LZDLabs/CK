#!/usr/bin/env bash
# Instala Geode CLI + SDK + binário do loader para compilar mods Android 64 em Linux x86_64.
# Uso: scripts/install/geode.sh [--dir DIR] [--version X.Y.Z] [--bin-dir DIR]
#   --version  outra versão do SDK (ex.: 6.0.0, usada pelo GeoBR); sem hash fixado
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

DIR="${GEODE_SDK:-$HOME/.geode/sdk}" V=$GEODE_SDK_VERSION BIN="$HOME/.local/bin"
while (($#)); do case $1 in
  --dir) DIR=${2:?}; shift 2 ;; --version) V=${2:?}; shift 2 ;; --bin-dir) BIN=${2:?}; shift 2 ;;
  -h|--help) sed -n '2,4p' "${BASH_SOURCE[0]}"; exit 0 ;;
  *) die "opção desconhecida: $1" ;;
esac; done
[[ $(uname -s)-$(uname -m) == Linux-x86_64 ]] || die "a CLI oficial de Linux é x86_64"
need git; need unzip
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

if ! have geode || ! version_ge "$(version_of geode --version)" "$GEODE_CLI_VERSION"; then
  log "Geode CLI $GEODE_CLI_VERSION"
  fetch "https://github.com/geode-sdk/cli/releases/download/v$GEODE_CLI_VERSION/geode-cli-v$GEODE_CLI_VERSION-linux.zip" \
    "$tmp/cli.zip" "$GEODE_CLI_LINUX_SHA256"
  unzip -q "$tmp/cli.zip" -d "$tmp/cli"
  mkdir -p "$BIN"; install -m 755 "$tmp/cli/geode" "$BIN/geode"
  [[ ":$PATH:" == *":$BIN:"* ]] || warn "adicione ao PATH: $BIN"
fi
if [[ ! -f $DIR/VERSION ]]; then
  log "Geode SDK $V em $DIR"
  mkdir -p "$(dirname "$DIR")"
  git -c advice.detachedHead=false clone -q --depth 1 --branch "v$V" https://github.com/geode-sdk/geode "$DIR"
fi
[[ $(<"$DIR/VERSION") == "$V" ]] || die "$DIR já contém o SDK $(<"$DIR/VERSION"); use --dir para outra pasta"
# `geode sdk install-binaries` exige um perfil com o jogo instalado. Num servidor
# não há jogo, então o loader vem direto do release, no lugar que o CMake procura.
if [[ ! -f $DIR/bin/$V/Geode.android64.so ]]; then
  sum=''; [[ $V == "$GEODE_SDK_VERSION" ]] && sum=$GEODE_ANDROID64_SHA256
  fetch "https://github.com/geode-sdk/geode/releases/download/v$V/geode-v$V-android64.zip" "$tmp/a64.zip" "$sum"
  mkdir -p "$DIR/bin/$V"; unzip -qo "$tmp/a64.zip" -d "$DIR/bin/$V"
fi
[[ -f $DIR/bin/$V/Geode.android64.so ]] || die "loader não encontrado depois da instalação"
log "pronto. Adicione ao shell:  export GEODE_SDK=$DIR"
