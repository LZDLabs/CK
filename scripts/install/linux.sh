#!/usr/bin/env bash
# Instala a base de desenvolvimento em Debian/Ubuntu ou Alpine.
# Uso: scripts/install/linux.sh [--extras] [--cross-arm64] [--jdk] [--all] [--dry-run]
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

EXTRAS=0 CROSS=0 JDK=0 DRY=0
for a in "$@"; do case $a in
  --extras) EXTRAS=1 ;; --cross-arm64) CROSS=1 ;; --jdk) JDK=1 ;;
  --all) EXTRAS=1 CROSS=1 JDK=1 ;; --dry-run) DRY=1 ;;
  -h|--help) sed -n '2,3p' "${BASH_SOURCE[0]}"; exit 0 ;;
  *) die "opção desconhecida: $a" ;;
esac; done
run() { if ((DRY)); then printf '+ %s\n' "$*"; else as_root "$@"; fi; }

if have apt-get; then
  pkgs=(git curl ca-certificates unzip zip xz-utils jq python3 python3-venv python3-pip
        build-essential clang cmake ninja-build pkg-config)
  ((EXTRAS)) && pkgs+=(clang-tidy clang-format libclang-rt-dev lld gdb valgrind strace ccache cppcheck shellcheck sqlite3 file)
  ((CROSS))  && pkgs+=(gcc-aarch64-linux-gnu g++-aarch64-linux-gnu qemu-user)
  ((JDK))    && pkgs+=(openjdk-21-jdk-headless)
  run apt-get update -qq
  run env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends "${pkgs[@]}"
elif have apk; then
  pkgs=(bash git curl ca-certificates unzip zip xz jq python3 py3-pip build-base clang cmake samurai
        linux-headers coreutils grep findutils)
  ((EXTRAS)) && pkgs+=(clang-extra-tools lld gdb valgrind strace ccache cppcheck shellcheck sqlite file)
  ((JDK))    && pkgs+=(openjdk21-jdk)
  ((CROSS))  && warn "Alpine não empacota um GCC cruzado glibc; use: docker run --platform linux/arm64 alpine"
  run apk add --no-cache "${pkgs[@]}"
else
  die "gerenciador não suportado. Pacotes equivalentes estão listados em environment/linux/README.md"
fi
((DRY)) || log "pronto. Confira com: scripts/doctor.sh --profile cpp"
