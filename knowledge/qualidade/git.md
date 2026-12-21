# Git

## Conceitos

- **Commit é um retrato imutável**; branch é um ponteiro móvel. `reflog` guarda por onde o `HEAD` passou, então quase nada se perde de verdade.
- **Três áreas**: diretório de trabalho, índice (*staging*) e histórico.
- **Merge × rebase**: merge preserva a história; rebase reescreve. Só reescreva o que ninguém mais usa.
- **`revert`** cria um commit que desfaz (seguro em branch compartilhada). **`reset`** move o ponteiro.
- **Segredo que entrou num commit está vazado**, mesmo removido depois. Troque a credencial primeiro.

## Exemplo

`bisect` automático encontra o commit que quebrou algo em log₂(n) passos:

```bash run
set -euo pipefail
repo="$(mktemp -d)"; trap 'rm -rf "$repo"' EXIT
cd "$repo"
git init -q -b main
git config user.name teste; git config user.email teste@example.invalid; git config commit.gpgsign false
for i in $(seq 1 20); do
  if ((i < 13)); then echo "ok" > status; else echo "quebrado" > status; fi
  echo "$i" > versao; git add .; git commit -q -m "mudança $i"
done

git bisect start HEAD HEAD~19 >/dev/null
# 0 = bom, 1–124 = ruim, 125 = não dá para testar este commit (ex.: não compila)
git bisect run grep -q ok status >/dev/null
[[ "$(git show -s --format=%s refs/bisect/bad)" == "mudança 13" ]]
git bisect reset >/dev/null 2>&1

# Recuperar um commit "perdido" por reset --hard
lost="$(git rev-parse HEAD)"
git reset -q --hard HEAD~3
[[ "$(git rev-parse 'HEAD@{1}')" == "$lost" ]]
git branch resgate 'HEAD@{1}'
[[ "$(git show resgate:versao)" == 20 ]]
```

Mensagem de commit que ajuda o próximo leitor:

```text
Corrige crash ao sair do menu durante o carregamento das notícias

O callback da requisição usava a tela já destruída. A tarefa agora
pertence à tela e é cancelada junto com ela.

Testado: build Android ARM64. Não testado em aparelho.
```

## Padrões recomendados

- Branch curta, um assunto, revisada antes de entrar em `main`.
- `git switch`, `git restore` e `git add -p`; leia `git diff --staged` antes de cada commit.
- `git push --force-with-lease`, nunca `--force`, e só na própria branch.
- Tag anotada por versão (`git tag -a v1.2.0`), igual ao número publicado.
- **Todo artefato publicado aponta para um commit.** Sem isso, ninguém reproduz o binário.
- `git worktree` para trabalhar em duas branches sem *stash*.

## Erros comuns

- `git add .` com `.env` ou keystore na pasta. O `check-secrets.sh --staged` pega a maioria.
- Versionar binários grandes: o histórico cresce para sempre. Use Releases ou Git LFS.
- Resolver conflito escolhendo um lado sem ler o outro.
- Um commit com refatoração, formatação e correção juntas.
- `git clean -fdx` sem `-n` antes.

## Limitações

Clone raso (`--depth`) atrapalha `bisect`, `blame` e `describe`. Não há permissão por pasta: quem lê o repositório lê tudo, inclusive o histórico.

## Referências

- [Pro Git](https://git-scm.com/book/pt-br/v2) · [Manual](https://git-scm.com/docs) · [git bisect](https://git-scm.com/docs/git-bisect)
- [Remover dados sensíveis](https://docs.github.com/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
