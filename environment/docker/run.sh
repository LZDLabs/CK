#!/usr/bin/env bash
# Roda um comando no contêiner, isolado: só a pasta indicada é visível, sem privilégios extras.
# Uso: environment/docker/run.sh [--image IMG] [--no-network] PASTA -- COMANDO...
set -euo pipefail
IMG=lz-dev:base NET=() DIR=
while (($#)); do case $1 in
  --image) IMG=${2:?}; shift 2 ;; --no-network) NET=(--network none); shift ;;
  --) shift; break ;; -h|--help) sed -n '2,3p' "$0"; exit 0 ;; *) DIR=$1; shift ;;
esac; done
[[ -d $DIR && $# -gt 0 ]] || { sed -n '3p' "$0" >&2; exit 2; }
exec docker run --rm --init "${NET[@]}" \
  --cap-drop ALL --security-opt no-new-privileges --pids-limit 1024 --memory 8g \
  --user "$(id -u):$(id -g)" -e HOME=/tmp \
  -v "$(cd "$DIR" && pwd):/work" -w /work "$IMG" "$@"
