#!/usr/bin/env bash
# Environment Doctor: diz o que existe, o que falta e como corrigir.
#
# Uso: scripts/doctor.sh [--profile base|cpp|node|python|android|geode|godot|docker|all]
#                        [--json] [--strict]
#   --profile  o que é OBRIGATÓRIO (padrão: base). O resto aparece como opcional.
#   --json     saída para máquinas
#   --strict   avisos também fazem sair com código 1
# Código de saída: 0 tudo certo · 1 falta algo obrigatório · 2 uso incorreto
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

PROFILE=base JSON=0 STRICT=0
while (($#)); do
  case $1 in
    --profile) PROFILE=${2:-}; shift 2 || exit 2 ;;
    --json) JSON=1; shift ;;
    --strict) STRICT=1; shift ;;
    -h|--help) sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "opção desconhecida: $1" >&2; exit 2 ;;
  esac
done
case $PROFILE in base|cpp|node|python|android|geode|godot|docker|all) ;; *) echo "perfil desconhecido: $PROFILE" >&2; exit 2 ;; esac

ROWS=() ERRORS=0 WARNS=0
# wants a,b -> verdadeiro se o perfil atual exige um deles
wants() {
  [[ $PROFILE == all ]] && return 0
  [[ ",$1," == *",base,"* || ",$1," == *",$PROFILE,"* ]]
}
# add STATUS NOME DETALHE [CORREÇÃO]; STATUS: ok warn error skip
add() {
  ROWS+=("$1"$'\x1f'"$2"$'\x1f'"$3"$'\x1f'"${4:-}")
  case $1 in error) ERRORS=$((ERRORS+1)) ;; warn) WARNS=$((WARNS+1)) ;; esac
}
# missing PERFIS NOME DETALHE CORREÇÃO -> error se exigido, skip se opcional
missing() { if wants "$1"; then add error "$2" "$3" "$4"; else add skip "$2" "$3" "$4"; fi; }

# tool PERFIS NOME COMANDO MÍNIMO CORREÇÃO [args de versão...]
tool() {
  local profiles=$1 name=$2 cmd=$3 min=$4 fix=$5 v; shift 5
  if ! have "$cmd"; then missing "$profiles" "$name" "não encontrado" "$fix"; return; fi
  v="$(version_of "$cmd" "${@:---version}")"
  if [[ -z $v ]]; then add warn "$name" "existe, mas não informou a versão" "$cmd ${*:---version}"
  elif [[ -n $min ]] && ! version_ge "$v" "$min"; then missing "$profiles" "$name" "$v é menor que o mínimo $min" "$fix"
  else add ok "$name" "$v"; fi
}

# --- sistema ---------------------------------------------------------------
OS="$(uname -s)" ARCH="$(uname -m)" DISTRO=""
[[ -r /etc/os-release ]] && DISTRO="$(. /etc/os-release && echo "${PRETTY_NAME:-$ID}")"
LIBC=glibc
if [[ $OS == Linux ]] && { ldd --version 2>&1 || true; } | grep -qi musl; then LIBC=musl; fi
[[ $OS == Linux ]] || LIBC=n/a
add ok sistema "$OS ${DISTRO:+($DISTRO) }$ARCH libc=$LIBC"
[[ -n ${TERMUX_VERSION:-} ]] && add warn termux "Termux $TERMUX_VERSION: bionic, sem Docker nem Android SDK oficial" "veja environment/android/README.md"
if [[ $LIBC == musl ]]; then
  add warn libc "musl: binários oficiais do NDK, Node e Godot são glibc" "use environment/docker/Dockerfile para Android/Geode/Godot"
fi
if [[ $OS == Linux && $ARCH != x86_64 ]]; then
  add warn arquitetura "NDK e build-tools do Google para Linux só existem em x86_64" "compile Android/Geode num host x86_64 ou na CI"
fi

free_kb="$(df -Pk "$LZ_ROOT" 2>/dev/null | awk 'NR==2{print $4}')"
if [[ -n $free_kb ]]; then
  if ((free_kb < 2*1024*1024)); then add warn disco "$((free_kb/1024)) MiB livres" "SDK Android + NDK ocupam cerca de 5 GiB"
  else add ok disco "$((free_kb/1024/1024)) GiB livres"; fi
fi

APT="scripts/install/linux.sh"
# --- base e C/C++ ----------------------------------------------------------
tool base git git "$MIN_GIT" "$APT"
tool base bash bash 4.4 "$APT"
tool base curl curl "" "$APT"
tool base python3 python3 "$MIN_PYTHON" "$APT"
tool cpp gcc g++ "$MIN_GCC" "$APT"
tool cpp clang clang++ "$MIN_CLANG" "$APT"
tool cpp,geode cmake cmake "$MIN_CMAKE" "$APT"
tool cpp,geode ninja ninja "$MIN_NINJA" "$APT"
tool cpp make make "" "$APT"
tool none ccache ccache "" "$APT --extras"
tool none gdb gdb "" "$APT --extras"
tool none valgrind valgrind "" "$APT --extras"
tool none shellcheck shellcheck "" "$APT --extras"
tool none aarch64-gcc aarch64-linux-gnu-g++ "" "$APT --cross-arm64"
if have qemu-aarch64 || have qemu-aarch64-static; then add ok qemu-aarch64 "disponível (testes ARM64 emulados)"
else add skip qemu-aarch64 "não encontrado" "$APT --cross-arm64"; fi

# --- Node, Python ----------------------------------------------------------
tool node,web node node "$MIN_NODE" "https://nodejs.org ou: nvm install $MIN_NODE"
tool node npm npm "" "vem com o Node.js"
if have python3 && ! python3 -c 'import venv, ensurepip' 2>/dev/null; then
  missing python python-venv "módulo venv/ensurepip ausente" "apt-get install python3-venv"
fi
tool python pip pip3 "" "python3 -m ensurepip ou apt-get install python3-pip"

# --- JVM / Android ---------------------------------------------------------
tool android jdk javac "$MIN_JDK" "$APT --jdk" -version
tool none gradle gradle "" "use o ./gradlew do projeto; o Gradle global é opcional"
if [[ -n ${JAVA_HOME:-} && ! -x $JAVA_HOME/bin/javac ]]; then
  add warn JAVA_HOME "aponta para $JAVA_HOME, que não tem bin/javac" "corrija ou remova a variável"
fi
if sdk="$(android_home)"; then
  add ok android-sdk "$sdk"
  if [[ -d $sdk/platforms/$ANDROID_PLATFORM ]]; then add ok android-platform "$ANDROID_PLATFORM"
  else missing android android-platform "$ANDROID_PLATFORM ausente" "scripts/install/android-sdk.sh"; fi
  if [[ -d $sdk/build-tools/$ANDROID_BUILD_TOOLS ]]; then add ok android-build-tools "$ANDROID_BUILD_TOOLS"
  else missing android android-build-tools "$ANDROID_BUILD_TOOLS ausente" "scripts/install/android-sdk.sh"; fi
  [[ -z ${ANDROID_HOME:-} ]] && add warn ANDROID_HOME "não definido (SDK achado em $sdk)" "export ANDROID_HOME=$sdk"
else
  missing android,geode android-sdk "nenhum SDK encontrado" "scripts/install/android-sdk.sh"
fi
if [[ -n ${ANDROID_HOME:-} && ! -d $ANDROID_HOME ]]; then
  add error ANDROID_HOME "aponta para uma pasta inexistente: $ANDROID_HOME" "corrija ou remova a variável"
fi
if ndk="$(android_ndk)" && [[ -n $ndk ]]; then
  ndk_v="$(sed -n 's/^Pkg.Revision *= *//p' "$ndk/source.properties" 2>/dev/null)"
  if version_ge "${ndk_v:-0}" 29; then add ok android-ndk "$ndk_v"
  else missing geode android-ndk "$ndk_v em $ndk é antigo: o Geode 6 precisa do r29 (std::atomic_ref)" "scripts/install/android-sdk.sh --ndk"; fi
else missing geode android-ndk "não encontrado" "scripts/install/android-sdk.sh --ndk"; fi

# --- Geode -----------------------------------------------------------------
tool geode geode-cli geode "$GEODE_CLI_VERSION" "scripts/install/geode.sh"
if gsdk="$(geode_sdk)"; then
  gv="$(<"$gsdk/VERSION")"
  if [[ $gv == "$GEODE_SDK_VERSION" ]]; then add ok geode-sdk "$gv em $gsdk"
  else add warn geode-sdk "$gv, mas o repositório fixa $GEODE_SDK_VERSION" "normal se o mod mira outra versão; confira o mod.json"; fi
  if compgen -G "$gsdk/bin/$gv/*" >/dev/null; then add ok geode-loader "bin/$gv: $(cd "$gsdk/bin/$gv" && echo *)"
  else missing geode geode-loader "sem binário do loader em $gsdk/bin/$gv" "scripts/install/geode.sh"; fi
else missing geode geode-sdk "não encontrado" "scripts/install/geode.sh"; fi

# --- Godot, Docker ---------------------------------------------------------
tool godot godot "${GODOT:-godot}" "$GODOT_VERSION" "scripts/install/godot.sh"
if have docker; then
  if docker info >/dev/null 2>&1; then add ok docker "$(docker version -f '{{.Server.Version}}' 2>/dev/null)"
  else missing docker docker "cliente instalado, mas o daemon não responde" "inicie o serviço (systemctl start docker) ou confira a permissão do usuário"; fi
else missing docker docker "não encontrado" "https://docs.docker.com/engine/install/"; fi

# --- configuração ----------------------------------------------------------
if [[ -d $LZ_ROOT/.git ]] && git -C "$LZ_ROOT" ls-files | grep -qE '(^|/)\.env$'; then
  add error segredos ".env versionado no Git" "git rm --cached .env e troque as credenciais"
fi
if have git && [[ $(git config --get core.autocrlf 2>/dev/null) == true ]]; then
  add warn autocrlf "core.autocrlf=true pode quebrar scripts .sh" "o .gitattributes já fixa LF; prefira autocrlf=input"
fi

# --- saída -----------------------------------------------------------------
if ((JSON)); then
  need python3
  printf '%s\n' "${ROWS[@]}" | python3 -c '
import json, sys
rows = [l.rstrip("\n").split("\x1f") for l in sys.stdin]
print(json.dumps({"profile": sys.argv[1], "errors": int(sys.argv[2]), "warnings": int(sys.argv[3]),
  "checks": [dict(zip(("status", "name", "detail", "fix"), r)) for r in rows]}, ensure_ascii=False, indent=2))
' "$PROFILE" "$ERRORS" "$WARNS"
else
  printf 'LZ Environment Doctor · perfil: %s\n\n' "$PROFILE"
  for r in "${ROWS[@]}"; do
    IFS=$'\x1f' read -r st name detail fix <<<"$r"
    case $st in
      ok) m="${C_OK}OK   ${C_OFF}" ;; warn) m="${C_WARN}AVISO${C_OFF}" ;;
      error) m="${C_ERR}FALTA${C_OFF}" ;; *) m="${C_DIM}opc. ${C_OFF}" ;;
    esac
    printf '%s  %-20s %s\n' "$m" "$name" "$detail"
    [[ -n $fix && $st != ok ]] && printf '       %-20s %s→ %s%s\n' '' "$C_DIM" "$fix" "$C_OFF"
  done
  printf '\n%d obrigatório(s) faltando, %d aviso(s).\n' "$ERRORS" "$WARNS"
fi
((ERRORS > 0)) && exit 1
((STRICT && WARNS > 0)) && exit 1
exit 0
