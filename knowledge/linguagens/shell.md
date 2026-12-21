# Shell scripting

Todos os scripts deste repositório são Bash, verificados com ShellCheck. A biblioteca comum está em [common.sh](../../scripts/lib/common.sh).

## Conceitos

- **Expansão e divisão em palavras**: `$var` sem aspas é quebrada em espaços e expandida como glob. Aspas são a regra, não a exceção.
- **Código de saída** é o resultado: 0 é sucesso. `if comando; then` testa isso direto.
- **`set -euo pipefail`**: para no erro, na variável indefinida e em falha no meio do pipe. O `-e` não vale dentro de `if`, `&&`, `||` nem em `local x=$(cmd)`.
- **Subshell**: `( … )` e cada lado de um pipe rodam em processo filho; variáveis alteradas lá se perdem.
- **POSIX `sh` ≠ Bash**: Alpine e Debian usam `ash`/`dash` em `/bin/sh`, sem arrays nem `[[ ]]`.

## Exemplo

```bash run
#!/usr/bin/env bash
set -euo pipefail

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT # limpa em sucesso, erro ou Ctrl-C

# Repete com espera crescente. Uso: retry TENTATIVAS COMANDO...
retry() {
  local max=$1 n=1 delay=0.01; shift
  until "$@"; do
    ((n >= max)) && return 1
    sleep "$delay"
    delay="$(awk -v d="$delay" 'BEGIN { print d * 2 }')"
    n=$((n + 1)) # ((n++)) devolve 1 quando n era 0 e derrubaria o script com set -e
  done
}

flaky() { echo x >> "$work/tries"; [[ $(wc -l < "$work/tries") -ge 3 ]]; }
retry 5 flaky
[[ $(wc -l < "$work/tries") -eq 3 ]]
if retry 2 false; then echo "deveria falhar" >&2; exit 1; fi

# Nomes com espaço e quebra de linha: separe com NUL, nunca com $(ls).
touch "$work/a b.txt" "$work/"$'c\nd.txt'
files=()
while IFS= read -r -d '' f; do files+=("$f"); done < <(find "$work" -name '*.txt' -print0)
[[ ${#files[@]} -eq 2 ]]

# Escrita atômica: grava ao lado e renomeia.
printf 'ok\n' > "$work/out.tmp" && mv "$work/out.tmp" "$work/out"

: "${OPCIONAL:=padrao}" # valor padrão sem ofender set -u
[[ $OPCIONAL == padrao ]]
```

## Padrões recomendados

- Monte comandos em array: `args=(-G Ninja); [[ -n $x ]] && args+=("-DX=$x"); cmake "${args[@]}"`.
- Mensagens de erro em stderr, dados em stdout: o script continua utilizável em pipe.
- `command -v` para detectar ferramenta (não `which`).
- Confira o hash de tudo o que baixar. Evite `curl … | bash` em automação.
- Passou de umas 200 linhas ou precisa de estruturas de dados: use Python.

## Erros comuns

- `rm -rf "$DIR/"` com `DIR` vazio. Use `"${DIR:?}"`.
- `cat f | while read l; do n=$((n+1)); done`: `n` se perde. Use `done < f`.
- `[ $a == $b ]` sem aspas quebra com valor vazio.
- `cmd | grep -q x` com `pipefail`: o `grep` sai cedo, `cmd` recebe SIGPIPE e o pipe "falha". Guarde a saída em variável antes.
- Ler um arquivo de log no mesmo comando que o redireciona: `>` esvazia antes da leitura.

## Limitações

macOS traz Bash 3.2 (sem `mapfile` nem arrays associativos) e ferramentas BSD, com `sed -i ''` e sem `sort -V` em versões antigas. No Windows, use Git Bash, WSL ou PowerShell. Fins de linha CRLF quebram scripts; o `.gitattributes` fixa LF.

## Referências

- [Manual do Bash](https://www.gnu.org/software/bash/manual/bash.html) · [ShellCheck wiki](https://www.shellcheck.net/wiki/)
- [POSIX Shell](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html) · [Bash Pitfalls](https://mywiki.wooledge.org/BashPitfalls)
