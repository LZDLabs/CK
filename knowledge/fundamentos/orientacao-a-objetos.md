# Programação orientada a objetos

## Conceitos

- **Encapsulamento** protege invariantes: o objeto nunca fica em estado inválido. Getter e setter para tudo não encapsula nada.
- **Polimorfismo**: quem chama depende da interface. É o que permite trocar rede real por falsa no teste.
- **Composição antes de herança**: herança acopla à implementação da base. Reserve-a para "é um" verdadeiro ou quando o framework exige (`Activity`, `CCLayer`, `Node3D`).
- **SOLID, em uma linha cada**: um motivo para mudar · estender sem editar · subtipo cumpre o contrato do tipo · interfaces pequenas · depender de abstração.
- **Objeto de valor** (imutável, igual por conteúdo) × **entidade** (igual por identidade).

## Exemplo

```python run
from __future__ import annotations

from collections.abc import Callable
from dataclasses import dataclass


@dataclass(frozen=True, order=True)
class Tokens:
    """Objeto de valor: impossível existir uma quantidade negativa."""
    amount: int

    def __post_init__(self) -> None:
        if self.amount < 0:
            raise ValueError("tokens não podem ser negativos")

    def __add__(self, other: Tokens) -> Tokens:
        return Tokens(self.amount + other.amount)

    def __sub__(self, other: Tokens) -> Tokens:
        return Tokens(self.amount - other.amount)  # a validação vem de graça


class Weapon:
    """Composição: comportamentos são partes, não uma árvore FlamingPiercingSword."""

    def __init__(self, base: int, effects: list[Callable[[int], int]] | None = None) -> None:
        self._base = base
        self._effects = list(effects or [])  # cópia: ninguém altera a lista por fora

    def hit(self) -> int:
        damage = self._base
        for effect in self._effects:
            damage = effect(damage)
        return damage


assert Tokens(5) + Tokens(3) == Tokens(8) and Tokens(1) < Tokens(2)
try:
    Tokens(5) - Tokens(6)
    raise AssertionError("aceitou negativo")
except ValueError:
    pass

fire = lambda d: d + 5
critical = lambda d: d * 2
effects = [fire, critical]
sword = Weapon(10, effects)
effects.clear()
assert sword.hit() == 30
```

## Padrões recomendados

- Construtor deixa o objeto pronto para uso; nada de `init()` esquecível.
- "Diga, não pergunte": `wallet.pay(x)` em vez de ler o saldo, comparar e gravar por fora.
- Classes `final` por padrão; herança é um contrato que se mantém para sempre.
- Prefira vários objetos pequenos a um `GameManager` de 3.000 linhas.

## Erros comuns

- **Quebrar Liskov**: quadrado que herda de retângulo e altera os dois lados.
- Chamar método virtual no construtor: em C++ roda a versão da base; em Java e Kotlin roda a da filha com campos ainda vazios.
- Devolver a coleção interna mutável.
- `equals` sem `hashCode`.
- Hierarquia funda para reaproveitar três linhas.

## Limitações

Grafos de objetos espalhados na memória são lentos em laços quentes; motores usam arrays de estruturas (ECS, *data-oriented design*). Para transformar dados, funções puras costumam ser mais simples: veja [programação funcional](programacao-funcional.md).

## Referências

- [C++ Core Guidelines: classes](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines#S-class) · [Kotlin: herança](https://kotlinlang.org/docs/inheritance.html)
- [Value object](https://martinfowler.com/bliki/ValueObject.html) · [Tell, don't ask](https://martinfowler.com/bliki/TellDontAsk.html)
