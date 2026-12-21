#!/usr/bin/env bash
# Compila um projeto Android (Gradle) e valida o APK/AAB gerado.
#
# Uso: build-system/android.sh PROJETO [--apk-debug] [--apk] [--aab] [--test] [--lint]
# Sem opções: --test --apk-debug.
# Assinatura de release (opcional), só por variável de ambiente:
#   LZ_KEYSTORE, LZ_KEYSTORE_PASSWORD, LZ_KEY_ALIAS, LZ_KEY_PASSWORD
# Sem elas, o release sai SEM assinatura e o script avisa.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib/common.sh"

SRC='' TASKS=() ; ARGS=("$@")
for a in "${ARGS[@]}"; do case $a in
  --apk-debug) TASKS+=(assembleDebug) ;; --apk) TASKS+=(assembleRelease) ;;
  --aab) TASKS+=(bundleRelease) ;; --test) TASKS+=(testDebugUnitTest) ;; --lint) TASKS+=(lintDebug) ;;
  -h|--help) sed -n '4,8p' "${BASH_SOURCE[0]}"; exit 0 ;;
  -*) die "opção desconhecida: $a" ;; *) SRC=$a ;;
esac; done
[[ -n $SRC && ( -f $SRC/settings.gradle || -f $SRC/settings.gradle.kts ) ]] || die "informe uma pasta com settings.gradle(.kts)"
((${#TASKS[@]})) || TASKS=(testDebugUnitTest assembleDebug)
ANDROID_HOME="$(android_home)" || die "Android SDK não encontrado: scripts/install/android-sdk.sh"
export ANDROID_HOME ANDROID_SDK_ROOT="$ANDROID_HOME"
need java "scripts/install/linux.sh --jdk"

if [[ -x $SRC/gradlew ]]; then G=(./gradlew); else need gradle; warn "sem gradlew; usando o Gradle global"; G=(gradle); fi
stamp="$(mktemp)"; trap 'rm -f "$stamp"' EXIT
(cd "$SRC" && "${G[@]}" --console=plain "${TASKS[@]}")

# Só valida o que ESTE build produziu; um APK antigo não conta como sucesso.
mapfile -t out < <(find "$SRC" -path '*/build/outputs/*' \( -name '*.apk' -o -name '*.aab' \) -newer "$stamp")
if [[ " ${TASKS[*]} " == *assemble* || " ${TASKS[*]} " == *bundle* ]] && ((${#out[@]} == 0)); then
  warn "nenhum artefato novo (Gradle UP-TO-DATE?); validando os existentes"
  mapfile -t out < <(find "$SRC" -path '*/build/outputs/*' \( -name '*.apk' -o -name '*.aab' \))
fi
for f in "${out[@]}"; do "$LZ_ROOT/build-system/verify-artifact.sh" "$f"; done
