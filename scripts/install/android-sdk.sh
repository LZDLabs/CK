#!/usr/bin/env bash
# Instala o Android SDK pelas fontes oficiais do Google (Linux x86_64).
# Uso: scripts/install/android-sdk.sh [--dir DIR] [--ndk]
# Ao instalar, você aceita a licença: https://developer.android.com/studio/terms
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

DIR="${ANDROID_HOME:-$HOME/Android/Sdk}" NDK=0
while (($#)); do case $1 in
  --dir) DIR=${2:?}; shift 2 ;; --ndk) NDK=1; shift ;;
  -h|--help) sed -n '2,4p' "${BASH_SOURCE[0]}"; exit 0 ;;
  *) die "opção desconhecida: $1" ;;
esac; done
[[ $(uname -s)-$(uname -m) == Linux-x86_64 ]] || die "o Google só publica build-tools/NDK de Linux para x86_64"
need unzip; need java "scripts/install/linux.sh --jdk"

SDKM="$DIR/cmdline-tools/latest/bin/sdkmanager"
if [[ ! -x $SDKM ]]; then
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  log "baixando command-line tools $ANDROID_CMDLINE_TOOLS"
  fetch "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS}_latest.zip" \
    "$tmp/clt.zip" "sha1:$ANDROID_CMDLINE_TOOLS_SHA1"
  unzip -q "$tmp/clt.zip" -d "$tmp"
  mkdir -p "$DIR/cmdline-tools"
  mv "$tmp/cmdline-tools" "$DIR/cmdline-tools/latest"
fi
pkgs=(platform-tools "platforms;$ANDROID_PLATFORM" "build-tools;$ANDROID_BUILD_TOOLS")
((NDK)) && pkgs+=("ndk;$ANDROID_NDK")
log "instalando ${pkgs[*]}"
# `yes` morre com SIGPIPE quando o sdkmanager termina; isso não é um erro.
set +o pipefail
yes | "$SDKM" --sdk_root="$DIR" "${pkgs[@]}" | grep -vE '^\[|^Unzipping|^Downloading|ETA' || true
set -o pipefail
[[ -d $DIR/platforms/$ANDROID_PLATFORM && -d $DIR/build-tools/$ANDROID_BUILD_TOOLS ]] || die "sdkmanager terminou, mas faltam pacotes"
if ((NDK)); then [[ -d $DIR/ndk/$ANDROID_NDK ]] || die "o NDK não foi instalado"; fi
log "pronto. Adicione ao shell:  export ANDROID_HOME=$DIR"
