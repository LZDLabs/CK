# Testes do repositório

| Arquivo | Confere |
|---|---|
| [check_docs.py](check_docs.py) | Arquivos obrigatórios, seções, índices, links internos, âncoras e JSON |
| [run_snippets.py](run_snippets.py) | Executa os blocos marcados com `run` |
| [test_scripts.sh](test_scripts.sh) | Doctor, detector de segredos, verificador de artefatos e empacotador, com casos bons e ruins |

```bash
python3 tests/check_docs.py
python3 tests/run_snippets.py knowledge/linguagens/cpp.md
tests/test_scripts.sh
scripts/validate.sh              # tudo, mais os templates
```

## Exemplos executáveis

Um bloco aberto com a linguagem seguida de `run` roda em pasta temporária e **precisa falhar** se o resultado estiver errado: use `assert` ou equivalente. Sem a ferramenta da linguagem, o exemplo aparece como pulado, não como aprovado.

Links externos não são verificados aqui, para a CI não depender de sites de terceiros.
