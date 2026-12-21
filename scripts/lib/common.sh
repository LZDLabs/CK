#!/usr/bin/env bash
# Funções comuns. Use com: source "$(dirname "$0")/lib/common.sh"
# Não define `set -e`: quem inclui decide.

LZ_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export LZ_ROOT
# shellcheck source=../../toolchains/versions.env
source "$LZ_ROOT/toolchains/versions.env"

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_ERR=$'\e[31m' C_DIM=$'\e[2m' C_OFF=$'\e[0m'
else
  C_OK='' C_WARN='' C_ERR='' C_DIM='' C_OFF=''
fi
export C_OK C_WARN C_ERR C_DIM C_OFF

log()  { printf '%s==>%s %s\n' "$C_OK" "$C_OFF" "$*"; }
warn() { printf '%saviso:%s %s\n' "$C_WARN" "$C_OFF" "$*" >&2; }
die()  { printf '%serro:%s %s\n' "$C_ERR" "$C_OFF" "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
need() { have "$1" || die "comando ausente: $1. ${2:-Rode scripts/doctor.sh}"; }

# version_ge 3.28.3 3.25 -> 0 quando o primeiro é maior ou igual ao segundo
version_ge() { [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" == "$2" ]]; }

# Primeiro número de versão na saída de um comando; vazio se não houver.
# JAVA_TOOL_OPTIONS faz a JVM imprimir "Picked up ..." antes da versão.
version_of() {
  "$@" 2>&1 | grep -v '^Picked up' | grep -oE '[0-9]+(\.[0-9]+)+|\b[0-9]{2}\b' | head -n1 || true
}

# fetch URL DESTINO [sha256|sha1:HASH] — baixa para arquivo temporário e só
# move para o destino depois de conferir o hash.
fetch() {
  local url=$1 dest=$2 sum=${3:-} tmp actual
  need curl
  tmp="$(mktemp "${dest}.XXXXXX")"
  if ! curl -fsSL --retry 3 --retry-delay 2 -o "$tmp" "$url"; then
    rm -f "$tmp"; die "falha ao baixar $url (rede bloqueada ou URL mudou)"
  fi
  if [[ -n "$sum" ]]; then
    if [[ "$sum" == sha1:* ]]; then
      actual="sha1:$(sha1sum "$tmp" | cut -d' ' -f1)"
    else
      actual="$(sha256sum "$tmp" | cut -d' ' -f1)"
    fi
    if [[ "$actual" != "$sum" ]]; then
      rm -f "$tmp"; die "hash diferente em $url: esperado $sum, obtido $actual"
    fi
  fi
  mv "$tmp" "$dest"
}

# Prefixo com sudo só quando necessário e disponível.
as_root() {
  if [[ $EUID -eq 0 ]]; then "$@"
  elif have sudo; then sudo "$@"
  else die "é preciso root para: $*"; fi
}

android_home() {
  local d
  for d in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" /opt/android-sdk "$HOME/Android/Sdk" "$HOME/Library/Android/sdk"; do
    [[ -n "$d" && -d "$d/platforms" ]] && { printf '%s\n' "$d"; return 0; }
  done
  return 1
}

android_ndk() {
  # Ordem: LZ_NDK_HOME (escolha explícita), a versão fixada, ANDROID_NDK_HOME, a mais nova do SDK.
  # ANDROID_NDK_HOME não vem primeiro: os runners do GitHub já a definem com um NDK antigo.
  local sdk d
  if [[ -n "${LZ_NDK_HOME:-}" ]]; then printf '%s\n' "$LZ_NDK_HOME"; return 0; fi
  sdk="$(android_home || true)"
  if [[ -n "$sdk" && -d "$sdk/ndk/$ANDROID_NDK" ]]; then printf '%s\n' "$sdk/ndk/$ANDROID_NDK"; return 0; fi
  if [[ -n "${ANDROID_NDK_HOME:-}" && -d "$ANDROID_NDK_HOME" ]]; then printf '%s\n' "$ANDROID_NDK_HOME"; return 0; fi
  [[ -n "$sdk" ]] || return 1
  d="$(find "$sdk/ndk" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -V | tail -n1)"
  [[ -n "$d" ]] && printf '%s\n' "$d"
}

geode_sdk() {
  local d
  for d in "${GEODE_SDK:-}" /opt/geode/sdk "$HOME/.geode/sdk"; do
    [[ -n "$d" && -f "$d/VERSION" ]] && { printf '%s\n' "$d"; return 0; }
  done
  return 1
}
