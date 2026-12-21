#!/usr/bin/env bash
# Empacota uma pasta de forma reproduzível (mesma entrada = mesmo hash) + SHA256SUMS.
# Uso: build-system/package.sh PASTA NOME-VERSAO [DESTINO=dist]
set -euo pipefail
case ${1:-} in -h|--help) sed -n '2,3p' "${BASH_SOURCE[0]}"; exit 0 ;; esac
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib/common.sh"

SRC=${1:-} NAME=${2:-} DEST=${3:-dist}
[[ -d $SRC && -n $NAME ]] || die "uso: package.sh PASTA NOME-VERSAO [DESTINO]"
[[ $NAME =~ ^[A-Za-z0-9._-]+$ ]] || die "nome inválido: $NAME"
[[ -n "$(find "$SRC" -type f -print -quit)" ]] || die "$SRC está vazia"
"$LZ_ROOT/scripts/check-secrets.sh" --path "$SRC"
mkdir -p "$DEST"
# SOURCE_DATE_EPOCH: https://reproducible-builds.org/specs/source-date-epoch/
epoch="${SOURCE_DATE_EPOCH:-$(git -C "$LZ_ROOT" log -1 --format=%ct 2>/dev/null || echo 0)}"
tar --sort=name --mtime="@$epoch" --owner=0 --group=0 --numeric-owner --format=gnu \
  --transform "s,^\.,$NAME," -C "$SRC" -cf - . | gzip -n -9 > "$DEST/$NAME.tar.gz"
(cd "$DEST" && sha256sum "$NAME.tar.gz" > "$NAME.SHA256SUMS" && sha256sum -c --quiet "$NAME.SHA256SUMS")
"$LZ_ROOT/build-system/verify-artifact.sh" "$DEST/$NAME.tar.gz"
