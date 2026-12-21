#!/usr/bin/env bash
# Testa o comportamento dos scripts, inclusive os casos que DEVEM falhar.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fails=0
# A saída vai para log.new e só depois vira log: assim o caso seguinte consegue
# ler o log do anterior (com `>log` direto, ele seria esvaziado antes da leitura).
run() { "$@" >"$T/log.new" 2>&1; local rc=$?; mv "$T/log.new" "$T/log"; return $rc; }
ok()  { if run "${@:2}"; then echo "ok    $1"; else echo "FALHA $1"; tail -8 "$T/log" | sed 's/^/      /'; fails=$((fails+1)); fi; }
bad() { if run "${@:2}"; then echo "FALHA $1 (deveria recusar)"; fails=$((fails+1)); else echo "ok    $1"; fi; }

# --- common.sh
# shellcheck source=../scripts/lib/common.sh
source scripts/lib/common.sh
ok  "version_ge 3.28.3 >= 3.25"      version_ge 3.28.3 3.25
ok  "version_ge 10.0 >= 9.9"         version_ge 10.0 9.9
bad "version_ge 3.9 >= 3.11"         version_ge 3.9 3.11
echo conteudo > "$T/src"
ok  "fetch com hash certo"           bash -c "source scripts/lib/common.sh; fetch file://$T/src $T/a $(sha256sum "$T/src" | cut -d' ' -f1)"
bad "fetch com hash errado"          bash -c "source scripts/lib/common.sh; fetch file://$T/src $T/b deadbeef"
ok  "download recusado não fica no disco" test ! -e "$T/b"

# --- doctor
ok  "doctor --json é JSON válido"    bash -c 'scripts/doctor.sh --json | python3 -c "import json,sys; d=json.load(sys.stdin); assert d[\"checks\"]"'
bad "doctor recusa perfil inventado" scripts/doctor.sh --profile xyz
mkdir "$T/bin"; for c in bash dirname sed uname awk df grep head sort cat ldd git python3 env; do ln -s "$(command -v $c)" "$T/bin/"; done
bad "doctor acusa ferramenta ausente" env PATH="$T/bin" scripts/doctor.sh --profile cpp
ok  "  e diz como corrigir"          grep -q 'scripts/install/linux.sh' "$T/log"
ok  "doctor acusa ANDROID_HOME inválido" bash -c 'ANDROID_HOME=/nao/existe scripts/doctor.sh | grep -q "pasta inexistente"'

# --- instaladores: só validação de argumentos e simulação
ok  "linux.sh --dry-run"             scripts/install/linux.sh --all --dry-run
for s in linux android-sdk geode godot; do bad "$s.sh recusa opção inválida" "scripts/install/$s.sh" --xyz; done

# --- segredos (montados em partes para este arquivo não ser um falso positivo)
mkdir "$T/clean" "$T/leak" "$T/anon" "$T/envf"
echo 'token vem de process.env.TOKEN' > "$T/clean/a.js"
echo "k='gh""p_$(printf 'a%.0s' {1..36})'" > "$T/leak/a.js"
jwt() { printf 'eyJhbGciOiJIUzI1NiJ9.%s.assinaturaassinatura' "$(printf '{"role":"%s"}' "$1" | base64 -w0 | tr -d '=' | tr '+/' '-_')"; }
jwt anon > "$T/anon/a.txt"; echo X=1 > "$T/envf/.env"
ok  "check-secrets aceita código limpo"     scripts/check-secrets.sh --path "$T/clean"
bad "check-secrets acusa token"             scripts/check-secrets.sh --path "$T/leak"
cp "$T/log" "$T/leaklog"
ok  "  dizendo onde está"                   grep -q 'a.js:1: token do GitHub' "$T/log"
bad "  sem imprimir o valor"                grep -rq aaaaaaaa "$T/leaklog"
ok  "check-secrets aceita JWT anon"         scripts/check-secrets.sh --path "$T/anon"
jwt service_role > "$T/anon/a.txt"
bad "check-secrets acusa JWT service_role"  scripts/check-secrets.sh --path "$T/anon"
bad "check-secrets acusa arquivo .env"      scripts/check-secrets.sh --path "$T/envf"

# --- escolha do NDK: a versão fixada vence a ANDROID_NDK_HOME herdada do sistema
mkdir -p "$T/ndk27" "$T/sdk/platforms" "$T/sdk/ndk/$(. toolchains/versions.env; echo "$ANDROID_NDK")"
ndk_env=(env -u LZ_NDK_HOME ANDROID_HOME="$T/sdk" ANDROID_NDK_HOME="$T/ndk27")
# shellcheck disable=SC2016  # expande dentro do bash -c
which_ndk='source scripts/lib/common.sh; [[ $(android_ndk) == "$1" ]]'
ok  "NDK fixado vence ANDROID_NDK_HOME" "${ndk_env[@]}" bash -c "$which_ndk" _ "$T/sdk/ndk/$(. toolchains/versions.env; echo "$ANDROID_NDK")"
ok  "LZ_NDK_HOME vence o fixado"        "${ndk_env[@]}" LZ_NDK_HOME="$T/ndk27" bash -c "$which_ndk" _ "$T/ndk27"
rmdir "$T/sdk/ndk/"*
ok  "sem o fixado, usa ANDROID_NDK_HOME" "${ndk_env[@]}" bash -c "$which_ndk" _ "$T/ndk27"

# --- empacotamento
ok  "package.sh"                     env SOURCE_DATE_EPOCH=1 build-system/package.sh "$T/clean" x-1.0 "$T/d1"
sleep 1; touch "$T/clean/a.js"
ok  "package.sh de novo"             env SOURCE_DATE_EPOCH=1 build-system/package.sh "$T/clean" x-1.0 "$T/d2"
ok  "  pacote é reproduzível"        cmp "$T/d1/x-1.0.tar.gz" "$T/d2/x-1.0.tar.gz"
bad "package.sh recusa segredo"      build-system/package.sh "$T/leak" y-1.0 "$T/d3"
bad "package.sh recusa nome com /"   build-system/package.sh "$T/clean" ../y "$T/d3"

# --- validação de artefatos
echo lixo > "$T/x.apk"; : > "$T/vazio.so"
bad "verify-artifact recusa APK falso"      build-system/verify-artifact.sh "$T/x.apk"
bad "verify-artifact recusa arquivo vazio"  build-system/verify-artifact.sh "$T/vazio.so"
python3 - "$T" <<'P'
import json, sys, zipfile
with zipfile.ZipFile(sys.argv[1] + "/sem.geode", "w") as z:
    z.writestr("mod.json", json.dumps({"id": "a.b", "version": "1.0.0", "geode": "6.1.0"}))
P
bad "verify-artifact recusa .geode sem binário" build-system/verify-artifact.sh "$T/sem.geode"
ok  "verify-artifact lê ELF"         build-system/verify-artifact.sh "$(command -v bash)"

echo "$fails falha(s)"; ((fails == 0))
