# Arquitetura de software

## Conceitos

- **Arquitetura é o que custa caro mudar**: fronteiras, formato dos dados, quem é a fonte da verdade.
- **Dependências apontam para o domínio.** Regra de negócio não importa HTTP, SQL nem a engine.
- **Fonte única da verdade**: todo dado tem um dono; o resto é cache e pode ser refeito.
- **Zona de confiança**: tudo o que roda no aparelho do usuário é hostil. Saldo, vitória e permissão se decidem no servidor.
- **Consistência × disponibilidade**: sem rede, ou você recusa ou aceita e concilia depois. Escolha por operação.
- **Modos de falha**: para cada chamada externa defina timeout, repetição, idempotência e o que o usuário vê.

## Exemplo

Núcleo puro com bordas trocáveis. A regra roda igual em teste, app e servidor:

```python run
from dataclasses import dataclass, replace
from typing import Protocol


# --- domínio: sem I/O, sem relógio, sem aleatório escondido
@dataclass(frozen=True)
class Player:
    id: str
    tokens: int
    owned: frozenset[str] = frozenset()


class Refused(Exception):
    pass


def buy(player: Player, item: str, price: int) -> Player:
    if item in player.owned:
        raise Refused("já possui")
    if player.tokens < price:
        raise Refused("saldo insuficiente")
    return replace(player, tokens=player.tokens - price, owned=player.owned | {item})


# --- porta: o que a aplicação precisa, no vocabulário dela
class Players(Protocol):
    def get(self, id: str) -> tuple[Player, int]: ...
    def save(self, player: Player, expected_version: int) -> bool: ...


# --- caso de uso: o preço vem do catálogo do servidor, nunca do cliente
def purchase(players: Players, catalog: dict[str, int], player_id: str, item: str) -> Player:
    for _ in range(3):
        player, version = players.get(player_id)
        updated = buy(player, item, catalog[item])
        if players.save(updated, version):  # trava otimista
            return updated
    raise Refused("concorrência alta, tente de novo")


# --- adaptador de teste; em produção seria SQL: UPDATE … WHERE version = $1
class MemoryPlayers:
    def __init__(self, *players: Player) -> None:
        self.rows = {p.id: (p, 1) for p in players}
        self.conflicts = 0

    def get(self, id: str) -> tuple[Player, int]:
        return self.rows[id]

    def save(self, player: Player, expected_version: int) -> bool:
        if self.conflicts:
            self.conflicts -= 1
            return False
        if self.rows[player.id][1] != expected_version:
            return False
        self.rows[player.id] = (player, expected_version + 1)
        return True


repo = MemoryPlayers(Player("ana", 100))
repo.conflicts = 1
assert purchase(repo, {"skin": 60}, "ana", "skin").tokens == 40
try:
    purchase(repo, {"skin": 60}, "ana", "skin")
    raise AssertionError("comprou duas vezes")
except Refused as e:
    assert str(e) == "já possui"
```

Este é o desenho comum aos três jogos do usuário: cliente só pede, servidor decide, histórico imutável registra. Veja o [template Supabase](../../templates/supabase/migrations/20260101000000_init.sql).

## Padrões recomendados

- **Monólito modular primeiro.** Separe em serviços por necessidade concreta: escala, linguagem ou isolamento diferentes.
- Idempotência em toda escrita repetível: o cliente gera um `request_id` e o servidor o guarda como único.
- Compatibilidade: campos novos opcionais, leitor tolerante, versão mínima do cliente controlada pelo servidor.
- Simulação determinística quando o resultado precisa ser auditado: o servidor do PulseBreak reexecuta o replay.
- Um diagrama por nível (contexto, contêiner, componente) e só o que a equipe consegue manter atualizado.

## Erros comuns

- Microserviços compartilhando um banco: monólito distribuído.
- Cache sem regra de invalidação nem prazo.
- Repetir sem limite nem *jitter*: transforma lentidão em queda.
- Camadas que só repassam chamadas.
- Confiar em verificação feita no cliente, inclusive APK ofuscado.

## Limitações

Exemplo e tabelas não substituem números: estime usuários, requisições por segundo e volume antes de escolher tecnologia. Exatamente-uma-vez não existe na rede; existe pelo-menos-uma-vez com processamento idempotente.

## Referências

- [C4 model](https://c4model.com/) · [Hexagonal architecture](https://alistair.cockburn.us/hexagonal-architecture/) · [The Twelve-Factor App](https://12factor.net/pt_br/)
- [AWS Builders' Library: timeouts e retries](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/) · [Azure: padrões de nuvem](https://learn.microsoft.com/azure/architecture/patterns/)
