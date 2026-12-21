#!/usr/bin/env bash
# Validação do repositório. É o mesmo comando que a CI usa.
# Uso: scripts/validate.sh [--quick] [--strict]
#   --quick   só análise estática e documentação (segundos)
#   --strict  verificação pulada por falta de ferramenta conta como falha
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
cd "$LZ_ROOT" || exit 1
QUICK=0 STRICT=0
for a in "$@"; do case $a in --quick) QUICK=1 ;; --strict) STRICT=1 ;;
  -h|--help) sed -n '2,5p' "${BASH_SOURCE[0]}"; exit 0 ;; *) die "opção desconhecida: $a" ;; esac; done
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
PASS=() FAIL=() SKIP=()
# Cada passo roda em subshell: um `cd` dentro dele não afeta os outros.
step() {
  local name=$1 t0=$SECONDS; shift
  if ("$@") >"$T/log" 2>&1; then PASS+=("$name"); printf '%sPASSOU%s %s (%ss) %s\n' "$C_OK" "$C_OFF" "$name" $((SECONDS-t0)) "$(tail -n1 "$T/log" | cut -c1-110)"
  else FAIL+=("$name"); printf '%sFALHOU%s %s\n' "$C_ERR" "$C_OFF" "$name"; tail -n 40 "$T/log" | sed 's/^/    /'; fi
}
skip() { SKIP+=("$1"); printf '%sPULADO%s %s: %s\n' "$C_WARN" "$C_OFF" "$1" "$2"; }

mapfile -t SH < <(git ls-files -co --exclude-standard '*.sh')
# shellcheck disable=SC2317  # chamadas por step "$@"
{
bash_syntax() { local f; for f in "${SH[@]}"; do bash -n "$f" || return 1; done; }
yaml_ok() { yamllint -s -d '{extends: relaxed, rules: {line-length: disable}}' .github; }
# Dependências e builds de teste ficam em pasta temporária, nunca nos templates.
web() { cp -r templates/web "$T/web" && cd "$T/web" && rm -rf node_modules && npm ci --no-audit --no-fund && npm test && npm run build; }
backend() { cd templates/backend-node && node --test; }
godot_t() { cp -r templates/game-godot "$T/godot" && godot --headless --path "$T/godot" --script res://tests/run_tests.gd; }
}

step "sintaxe bash" bash_syntax
if have shellcheck; then step shellcheck shellcheck -x -P SCRIPTDIR "${SH[@]}"; else skip shellcheck "não instalado"; fi
if have actionlint; then step actionlint actionlint; else skip actionlint "não instalado"; fi
if have yamllint; then step yamllint yaml_ok; else skip yamllint "não instalado"; fi
step documentação python3 tests/check_docs.py
step credenciais scripts/check-secrets.sh
if ((!QUICK)); then
  step scripts tests/test_scripts.sh
  step "exemplos da documentação" python3 tests/run_snippets.py
  if have ninja; then
    step "template C++ (gcc, estática)" build-system/cpp.sh templates/cpp-cmake --out "$T/cpp1"
    step "template C++ (compartilhada, ASan)" build-system/cpp.sh templates/cpp-cmake --lib shared --sanitize address --out "$T/cpp2"
  else skip "template C++" "ninja ausente"; fi
  if have aarch64-linux-gnu-g++ && have qemu-aarch64; then
    step "template C++ (ARM64 em QEMU)" build-system/cpp.sh templates/cpp-cmake --arch arm64 --out "$T/cpp3"
  else skip "template C++ (ARM64)" "scripts/install/linux.sh --cross-arm64"; fi
  if have node; then step "template backend" backend; step "template web" web; else skip "templates Node" "node ausente"; fi
  if have docker && docker info >/dev/null 2>&1; then step "template Supabase" templates/supabase/tests/run.sh; else skip "template Supabase" "Docker indisponível"; fi
  if have godot; then step "template Godot" godot_t; else skip "template Godot" "scripts/install/godot.sh"; fi
fi
printf '\n%d passaram, %d falharam, %d pulados\n' "${#PASS[@]}" "${#FAIL[@]}" "${#SKIP[@]}"
((${#FAIL[@]})) && exit 1
((STRICT && ${#SKIP[@]})) && exit 1
exit 0
