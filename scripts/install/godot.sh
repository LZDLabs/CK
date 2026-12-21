#!/usr/bin/env bash
# Instala Godot (editor headless) e, com --templates, os export templates (~1 GB).
# Uso: scripts/install/godot.sh [--version X.Y.Z] [--templates] [--bin-dir DIR]
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

V=$GODOT_VERSION TPL=0 BIN="$HOME/.local/bin"
while (($#)); do case $1 in
  --version) V=${2:?}; shift 2 ;; --templates) TPL=1; shift ;; --bin-dir) BIN=${2:?}; shift 2 ;;
  -h|--help) sed -n '2,3p' "${BASH_SOURCE[0]}"; exit 0 ;;
  *) die "opção desconhecida: $1" ;;
esac; done
case $(uname -m) in x86_64) A=x86_64 ;; aarch64) A=arm64 ;; *) die "arquitetura sem binário oficial" ;; esac
need unzip; need sha512sum
base="https://github.com/godotengine/godot/releases/download/$V-stable"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
fetch "$base/SHA512-SUMS.txt" "$tmp/SHA512-SUMS.txt"
get() { fetch "$base/$1" "$tmp/$1"; (cd "$tmp" && grep -F "  $1" SHA512-SUMS.txt | sha512sum -c --quiet -) || die "hash inválido: $1"; }

name="Godot_v$V-stable_linux.$A"
log "Godot $V ($A)"; get "$name.zip"
unzip -q "$tmp/$name.zip" -d "$tmp"; mkdir -p "$BIN"; install -m 755 "$tmp/$name" "$BIN/godot"
if ((TPL)); then
  log "export templates"; get "Godot_v$V-stable_export_templates.tpz"
  dest="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$V.stable"
  unzip -q "$tmp/Godot_v$V-stable_export_templates.tpz" -d "$tmp/tpl"
  mkdir -p "$dest"; cp -r "$tmp/tpl/templates/." "$dest/"
fi
"$BIN/godot" --version
[[ ":$PATH:" == *":$BIN:"* ]] || warn "adicione ao PATH: $BIN"
