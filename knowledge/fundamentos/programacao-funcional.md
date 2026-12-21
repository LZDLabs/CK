# Programação funcional

## Conceitos

- **Função pura**: mesmo argumento, mesmo resultado, nenhum efeito. Testa sem preparo, guarda em cache e roda em paralelo.
- **Imutabilidade**: em vez de alterar, criar uma versão nova. Desfazer, comparar e compartilhar ficam simples.
- **Efeitos na borda**: ler → decidir (puro) → gravar.
- **Composição**: `map`, `filter`, `reduce` e funções pequenas encadeadas.
- **Erro como valor**: `Result`/`Either` deixa a falha na assinatura.
- **Tornar estados inválidos impossíveis de representar**: tipos-soma em vez de várias flags booleanas.

## Exemplo

Núcleo puro no estilo *reducer*. Aleatoriedade é parâmetro, então a mesma semente reproduz a partida:

```ts run
import assert from 'node:assert/strict';

type State = Readonly<{ seed: number; score: number; items: readonly string[] }>;
type Action = Readonly<{ type: 'hit'; points: number } | { type: 'open_crate' }>;

// Gerador determinístico (mulberry32): devolve o valor E a próxima semente.
// Bom para jogo e teste; NÃO serve para segurança.
function random(seed: number): [value: number, next: number] {
  const next = (seed + 0x6d2b79f5) | 0;
  let t = Math.imul(next ^ (next >>> 15), 1 | next);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return [((t ^ (t >>> 14)) >>> 0) / 4294967296, next];
}

const DROPS = [{ item: 'raro', weight: 10 }, { item: 'comum', weight: 90 }] as const;

function pick(value: number): string {
  let left = value * DROPS.reduce((sum, d) => sum + d.weight, 0);
  for (const d of DROPS) if ((left -= d.weight) < 0) return d.item;
  return DROPS.at(-1)!.item;
}

function reduce(state: State, action: Action): State {
  switch (action.type) {
    case 'hit': return { ...state, score: state.score + action.points };
    case 'open_crate': {
      const [value, seed] = random(state.seed);
      return { ...state, seed, items: [...state.items, pick(value)] };
    }
  }
}

const start: State = Object.freeze({ seed: 42, score: 0, items: [] });
const actions: Action[] = [{ type: 'hit', points: 10 }, { type: 'open_crate' }, { type: 'open_crate' }];
const a = actions.reduce(reduce, start);
assert.deepEqual(a, actions.reduce(reduce, start)); // repetível: base de replay e auditoria
assert.equal(a.score, 10);
assert.deepEqual(start.items, []); // o original não mudou

let state = start;
for (let i = 0; i < 10_000; i++) state = reduce({ ...state, items: [] }, { type: 'open_crate' });
let rare = 0;
for (let i = 0, s = 1; i < 20_000; i++) { const [v, n] = random(s); s = n; if (pick(v) === 'raro') rare++; }
assert.ok(rare > 1800 && rare < 2200, `~10% esperado, veio ${rare / 200}%`);
```

## Padrões recomendados

- Relógio, aleatório e I/O entram por parâmetro.
- Mutação local dentro de uma função continua pura vista de fora; use quando for mais clara ou rápida.
- `map`/`filter` para transformar, laço quando houver efeito ou saída antecipada.
- *Property-based testing* combina bem: "serializar e ler devolve o mesmo valor".

## Erros comuns

- Cópia rasa: `{...obj}` compartilha os objetos internos.
- `reduce` ilegível onde um laço bastava.
- `acc = [...acc, x]` em lista grande: O(n²).
- Efeito escondido em `map`, principalmente com avaliação preguiçosa, em que ele pode nunca rodar.

## Limitações

Copiar custa memória e GC: em laço de jogo a 60 FPS, reutilize buffers. Linguagens sem otimização de chamada de cauda (JavaScript na prática, Python, JVM) estouram a pilha em recursão longa; Kotlin tem `tailrec`.

## Referências

- [Functional core, imperative shell](https://www.destroyallsoftware.com/screencasts/catalog/functional-core-imperative-shell) · [Redux: reducers](https://redux.js.org/tutorials/fundamentals/part-3-state-actions-reducers)
- [Python: Functional HOWTO](https://docs.python.org/3/howto/functional.html) · [Java Streams](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/stream/package-summary.html)
