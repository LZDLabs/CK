#!/usr/bin/env bash
# Confere a estrutura de um artefato e imprime o SHA-256.
# Uso: build-system/verify-artifact.sh ARQUIVO [--require-signed]
# Aceita: .apk .aab .geode .zip .tar.gz .a .so e executáveis ELF.
set -euo pipefail
case ${1:-} in -h|--help) sed -n '2,4p' "${BASH_SOURCE[0]}"; exit 0 ;; esac
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib/common.sh"

F=${1:-} SIGNED=0; [[ ${2:-} == --require-signed ]] && SIGNED=1
[[ -n $F ]] || die "informe o arquivo"
[[ -s $F ]] || die "inexistente ou vazio: $F"
listing() { unzip -Z1 "$F"; }
elf_machine() { python3 - "$1" <<'P'
import struct, sys
h = open(sys.argv[1], "rb").read(20)
if h[:4] != b"\x7fELF": sys.exit("não é ELF: " + sys.argv[1])
order = "<" if h[5] == 1 else ">"
kind, machine = struct.unpack(order + "HH", h[16:20])
names = {3: "x86", 40: "ARM", 62: "x86-64", 183: "AArch64", 243: "RISC-V"}
types = {1: "objeto", 2: "executável", 3: "compartilhado/PIE"}
print(f"ELF {64 if h[4] == 2 else 32} bits {names.get(machine, machine)} {types.get(kind, kind)}")
P
}
build_tools() { local s; s="$(android_home)" || return 1; find "$s/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -n1; }

info=''
case $F in
  *.apk)
    unzip -tqq "$F" || die "ZIP corrompido"
    l="$(listing)"; grep -qx AndroidManifest.xml <<<"$l" || die "APK sem AndroidManifest.xml"
    grep -qx classes.dex <<<"$l" || die "APK sem classes.dex"
    bt="$(build_tools)" || die "build-tools são necessários para validar APK"
    badging="$("$bt/aapt2" dump badging "$F" 2>/dev/null || true)"
    info="$(sed -nE "s/^package: name='([^']*)' versionCode='([^']*)' versionName='([^']*)'.*/\1 \3 (\2)/p" <<<"$badging")"
    [[ -n $info ]] || die "aapt2 não conseguiu ler o pacote"
    "$bt/zipalign" -c -P 16 4 "$F" >/dev/null || warn "sem alinhamento de 16 KB (exigido pela Play para libs nativas)"
    if "$bt/apksigner" verify "$F" >/dev/null 2>&1; then info+=" · assinado"
    elif ((SIGNED)); then die "APK sem assinatura válida"; else info+=" · SEM assinatura"; warn "não instala sem assinar"; fi ;;
  *.aab)
    unzip -tqq "$F" || die "ZIP corrompido"
    l="$(listing)"
    for p in BundleConfig.pb base/manifest/AndroidManifest.xml base/dex/classes.dex; do
      grep -qx "$p" <<<"$l" || die "AAB sem $p"; done
    if grep -qE '^META-INF/.*\.(RSA|EC|DSA)$' <<<"$l"; then info='AAB · assinado'
    elif ((SIGNED)); then die "AAB sem assinatura"; else info='AAB · SEM assinatura'; fi ;;
  *.geode)
    unzip -tqq "$F" || die "ZIP corrompido"
    t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
    unzip -qo "$F" mod.json -d "$t" || die ".geode sem mod.json"
    IFS=$'\t' read -r id v g < <(python3 -c 'import json,sys; m=json.load(open(sys.argv[1])); print(m["id"],m["version"],m["geode"],sep="\t")' "$t/mod.json")
    bins="$(listing | grep -E '\.(so|dll|dylib)$' || true)"
    [[ -n $bins ]] || die ".geode sem binário para nenhuma plataforma"
    while read -r b; do [[ $b == "$id".* ]] || die "binário com nome inesperado: $b (id $id)"; done <<<"$bins"
    info="$id $v · Geode $g · $(tr '\n' ' ' <<<"$bins")"
    if grep -q 'android64\.so' <<<"$bins"; then
      unzip -qo "$F" "$id.android64.so" -d "$t"
      m="$(elf_machine "$t/$id.android64.so")"; [[ $m == *AArch64* ]] || die "android64.so não é AArch64: $m"; info+="· $m"
    fi ;;
  *.zip) unzip -tqq "$F" || die "ZIP corrompido"; info="$(listing | wc -l) entradas" ;;
  *.tar.gz|*.tgz) info="$(tar -tzf "$F" | wc -l) entradas" ;;
  *.a) info="biblioteca estática, $(ar t "$F" | wc -l) objeto(s)" ;;
  *) info="$(elf_machine "$F")" ;;
esac
printf '%sválido%s %s\n  %s\n  sha256 %s\n' "$C_OK" "$C_OFF" "$F" "$info" "$(sha256sum "$F" | cut -d' ' -f1)"
