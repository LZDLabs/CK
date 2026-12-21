# Design patterns

## Conceitos

Um padrão é um nome para uma solução recorrente. Serve para comunicar, não para enfeitar. Em linguagens com funções de primeira classe, vários somem:

| Problema | Padrão | Forma simples hoje |
|---|---|---|
| Trocar o algoritmo | Strategy | passar uma função |
| Avisar interessados | Observer | evento, callback, *signal* (Godot) |
| Criar sem fixar o tipo | Factory | função que devolve a interface |
| Encaixar API incompatível | Adapter | função ou classe fina na fronteira |
| Somar comportamento | Decorator | função que recebe e devolve função |
| Desfazer/refazer | Command | objeto com `apply` e `revert` |
| Comportamento por fase | State | união discriminada + tabela de transições |
| Reutilizar objetos caros | Object Pool | só com medição; comum em jogos |

## Exemplo

Command com histórico, como nos editores do PulseBreak e do GeoBR, e uma máquina de estados explícita:

```js run
import assert from 'node:assert/strict';

class History {
  #done = [];
  #undone = [];
  #limit;
  constructor(limit = 100) { this.#limit = limit; }
  run(command) {
    command.apply();
    this.#done.push(command);
    if (this.#done.length > this.#limit) this.#done.shift(); // memória limitada
    this.#undone.length = 0; // uma ação nova invalida o "refazer"
  }
  undo() { return this.#move(this.#done, this.#undone, 'revert'); }
  redo() { return this.#move(this.#undone, this.#done, 'apply'); }
  #move(from, to, action) {
    const command = from.pop();
    if (!command) return false;
    command[action]();
    to.push(command);
    return true;
  }
}

const moveObject = (object, to) => {
  const before = { x: object.x, y: object.y }; // guarda o estado, não recalcula
  return { apply: () => Object.assign(object, to), revert: () => Object.assign(object, before) };
};

const block = { x: 0, y: 0 };
const history = new History();
history.run(moveObject(block, { x: 5, y: 1 }));
history.run(moveObject(block, { x: 9, y: 9 }));
history.undo();
assert.deepEqual(block, { x: 5, y: 1 });
history.run(moveObject(block, { x: 7, y: 7 }));
assert.equal(history.redo(), false);
history.undo(); history.undo();
assert.deepEqual(block, { x: 0, y: 0 });
assert.equal(history.undo(), false);

// State: o que não está na tabela não acontece.
const transitions = {
  lobby: { start: 'playing' },
  playing: { finish: 'results', abort: 'lobby' },
  results: { again: 'lobby' },
};
const next = (state, event) => {
  const target = transitions[state][event];
  if (!target) throw new Error(`"${event}" não vale em "${state}"`);
  return target;
};
assert.equal(next(next('lobby', 'start'), 'finish'), 'results');
assert.throws(() => next('results', 'finish'), /não vale/);
```

## Padrões recomendados

- Comece pelo código direto e chegue ao padrão refatorando.
- **Portas e adaptadores**: o domínio define a interface; banco e rede a implementam.
- Injeção de dependência pelo construtor ou parâmetro, montada em um ponto só.
- Um "Outbox" (evento gravado na mesma transação do dado) para avisar outro sistema sem perder mensagem.

## Erros comuns

- Singleton como variável global disfarçada: atrapalha teste e esconde dependência.
- Observer sem cancelar a inscrição: vazamento e callback em objeto morto.
- Factory de uma implementação só.
- Command que guarda referência ao estado mutável em vez de uma cópia.
- Pool que devolve objeto com estado sujo.

## Limitações

O catálogo clássico nasceu de C++ e Smalltalk dos anos 90. Nomes iguais escondem variações grandes; explique o comportamento, não só o rótulo.

## Referências

- [Refactoring Guru](https://refactoring.guru/pt-br/design-patterns) · [Game Programming Patterns](https://gameprogrammingpatterns.com/contents.html)
- [Catálogo de Martin Fowler](https://martinfowler.com/eaaCatalog/) · [Transactional outbox](https://microservices.io/patterns/data/transactional-outbox.html)
