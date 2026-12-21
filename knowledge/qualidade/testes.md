# Testes

## Conceitos

- **Teste existe para permitir mudança** e para falhar quando algo importante quebra. Um teste que nunca falhou não provou nada: quebre o código de propósito uma vez.
- **Níveis**: unidade (regra pura, milissegundos), integração (banco real, HTTP real), ponta a ponta (poucos, fluxos críticos), manual em aparelho (o que não dá para automatizar).
- **Dublês**: *stub* responde, *mock* verifica chamadas, *fake* funciona de forma simplificada. Prefira *fakes* e dependências reais.
- **Determinismo**: relógio, aleatório, rede e ordem sob controle.
- **Cobertura** mostra o que não foi testado; não mostra se foi bem testado.

## Exemplo

Teste por propriedade: gera casos aleatórios, compara com uma regra que sempre vale e informa a semente para reproduzir.

```python run
import random


def split_teams(players: list[str], size: int) -> list[list[str]]:
    """Divide em times de até `size`, com tamanhos o mais iguais possível."""
    if size < 1:
        raise ValueError("size >= 1")
    count = -(-len(players) // size)  # teto da divisão
    return [players[i::count] for i in range(count)]


def check_split(rng: random.Random) -> None:
    size = rng.randint(1, 9)
    players = [f"p{i}" for i in range(rng.randint(0, 50))]
    teams = split_teams(players, size)
    sizes = [len(t) for t in teams]
    assert sorted(sum(teams, [])) == sorted(players), "ninguém some nem se repete"
    assert all(1 <= s <= size for s in sizes), "nenhum time vazio nem grande demais"
    assert not sizes or max(sizes) - min(sizes) <= 1, "times equilibrados"


def run_property(check, runs: int = 500, seed: int | None = None) -> None:
    base = random.randrange(2**32) if seed is None else seed
    for i in range(runs):
        try:
            check(random.Random(base + i))
        except Exception as e:
            raise AssertionError(f"falhou com seed={base + i}: {e}") from e


run_property(check_split)
assert split_teams([], 4) == [] and split_teams(list("abcde"), 4) == [["a", "c", "e"], ["b", "d"]]

# O teste detecta um bug plantado? Cortar em fatias deixa o último time menor que o permitido.
original = split_teams
split_teams = lambda p, s: [p[i:i + s] for i in range(0, len(p), s)]
try:
    run_property(check_split)
except AssertionError as e:
    assert "seed=" in str(e)
else:
    raise SystemExit("o teste não pega o erro")
split_teams = original
```

## Padrões recomendados

- Todo bug corrigido ganha um teste que falhava antes da correção.
- Um motivo por teste, com nome que descreve o comportamento: `repetir o requestId não duplica`.
- Banco: PostgreSQL real em contêiner, com as mesmas migrações. SQLite no lugar dele esconde diferenças.
- Teste os caminhos ruins: entrada inválida, sem permissão, repetição, timeout, saldo insuficiente.
- Teste de contrato entre versões: o cliente antigo ainda funciona com o servidor novo?
- Regressão visual com captura de tela só para telas estáveis.

## Erros comuns

- Testar a implementação (`foi chamado 1 vez`) em vez do resultado.
- `sleep(2)` esperando algo acontecer; espere pela condição, com prazo.
- Testes que dependem da ordem ou do banco deixado pelo anterior.
- Atualizar *snapshot* sem ler a diferença.
- `assert` compilado fora em Release: teste verde que não testa nada.
- Desligar o teste que falha para liberar a entrega.

## Limitações

Testes mostram a presença de erros, não a ausência. Neste ambiente não existe aparelho Android nem o jogo; declare isso no relatório em vez de supor.

## Referências

- [Vitest](https://vitest.dev/guide/) · [node:test](https://nodejs.org/docs/latest-v22.x/api/test.html) · [pytest](https://docs.pytest.org/) · [Playwright](https://playwright.dev/docs/intro)
- [Hypothesis](https://hypothesis.readthedocs.io/) · [CTest](https://cmake.org/cmake/help/latest/manual/ctest.1.html) · [Android: testes](https://developer.android.com/training/testing) · [Test pyramid](https://martinfowler.com/articles/practical-test-pyramid.html)
