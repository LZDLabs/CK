# JavaScript e TypeScript

Linguagem de navegador, servidor Node.js e ferramentas. Prefira TypeScript em código que vai durar.

## Conceitos

- **Event loop**: uma thread executa seu código. As microtarefas (promises) esvaziam por completo antes do próximo timer ou I/O. Um laço de 200 ms congela tudo nesse período.
- **`await` em série × em paralelo**: `await a(); await b();` soma os tempos. `Promise.all` corre junto e falha no primeiro erro; `Promise.allSettled` espera todos.
- **TypeScript some em tempo de execução.** `as User` não confere nada. Dado de fora (rede, disco, usuário) entra como `unknown` e é validado.
- **Tipagem estrutural**: compatibilidade pela forma. Use uniões discriminadas (`kind: 'ok' | 'erro'`) para o compilador cobrar todos os casos.
- **Números são `double`**: inteiros exatos até 2^53 − 1. IDs de 64 bits devem trafegar como string.
- **ESM × CommonJS**: `"type": "module"` no `package.json`; imports relativos precisam da extensão no Node.

## Exemplo

Concorrência limitada com cancelamento, útil para baixar muitos itens sem derrubar a API:

```ts run
import assert from 'node:assert/strict';

async function mapLimit<T, R>(
  items: readonly T[], limit: number, fn: (item: T, signal: AbortSignal) => Promise<R>,
): Promise<R[]> {
  if (!Number.isInteger(limit) || limit < 1) throw new RangeError('limit deve ser >= 1');
  const results = new Array<R>(items.length);
  const abort = new AbortController();
  let next = 0;
  const worker = async () => {
    while (next < items.length && !abort.signal.aborted) {
      const index = next++; // sem await entre ler e somar: não há corrida
      results[index] = await fn(items[index]!, abort.signal);
    }
  };
  try {
    await Promise.all(Array.from({ length: Math.min(limit, items.length) }, worker));
    return results;
  } catch (error) {
    abort.abort(error); // os outros trabalhadores param de pegar itens
    throw error;
  }
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
let running = 0, peak = 0;
const doubled = await mapLimit([5, 1, 4, 2, 3], 2, async (n) => {
  peak = Math.max(peak, ++running);
  await sleep(n);
  running--;
  return n * 2;
});
assert.deepEqual(doubled, [10, 2, 8, 4, 6]); // a ordem da entrada é mantida
assert.equal(peak, 2);

const seen: number[] = [];
await assert.rejects(mapLimit([1, 2, 3, 4], 1, async (n) => {
  seen.push(n);
  if (n === 2) throw new Error('falhou');
}), /falhou/);
assert.deepEqual(seen, [1, 2]);

// União discriminada: um estado novo sem tratamento vira erro de compilação.
type State = { kind: 'loading' } | { kind: 'ready'; items: string[] } | { kind: 'error'; message: string };
function label(s: State): string {
  switch (s.kind) {
    case 'loading': return 'Carregando…';
    case 'ready': return `${s.items.length} itens`;
    case 'error': return s.message;
    default: { const missing: never = s; return missing; }
  }
}
assert.equal(label({ kind: 'ready', items: ['a'] }), '1 itens');
```

## Padrões recomendados

- `strict`, `noUncheckedIndexedAccess` e `exactOptionalPropertyTypes` no `tsconfig`.
- `AbortSignal.timeout(ms)` em todo `fetch`; cheque `response.ok`, porque `fetch` não rejeita em 404 ou 500.
- `npm ci` na CI, com o lockfile versionado. Evite `"latest"`: o build muda sozinho.
- `??` para valor ausente; `||` também troca `0`, `''` e `false`.
- Trate `unhandledRejection` como falha: registre e encerre, deixando o supervisor reiniciar.
- CPU pesada em `worker_threads` ou em outro processo.

## Erros comuns

- `items.forEach(async …)`: ninguém espera as promises. Use `for…of` ou `Promise.all`.
- `[10, 9, 1].sort()` ordena como texto: `[1, 10, 9]`. Passe um comparador.
- `JSON.parse` sem `try` em dado externo.
- Mesclar objeto externo de forma recursiva permite `__proto__` (poluição de protótipo). Copie só campos conhecidos.
- `innerHTML` com dado do usuário é XSS. Use `textContent`.
- `new Date('2026-01-05')` é UTC, e `new Date('2026-01-05T00:00')` é local.

## Limitações

O remover de tipos do Node (`--experimental-strip-types`) não aceita `enum`, `namespace` nem propriedades de parâmetro, e não checa tipos: rode `tsc --noEmit` também. `node:sqlite` ainda emite aviso de recurso experimental no Node 22.

## Referências

- [MDN JavaScript](https://developer.mozilla.org/docs/Web/JavaScript) · [Node.js](https://nodejs.org/docs/latest-v22.x/api/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html) · [Event loop do Node](https://nodejs.org/en/learn/asynchronous-work/event-loop-timers-and-nexttick)
