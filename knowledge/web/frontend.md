# Frontend

LZ Labs usa Next.js 16 + React 19 + Tailwind 4; o PulseBreak usa Preact + Canvas; Mods.geode é estático.

## Conceitos

- **UI = função do estado.** Guarde o mínimo e derive o resto.
- **Quatro tipos de estado**: do servidor (cache), da URL (filtro, página), global (sessão, tema) e local (campo aberto). Misturá-los causa a maioria dos bugs.
- **Renderização**: estática (padrão), no servidor (por requisição), no cliente (interativa). Comece pela mais simples que atende.
- **Quatro estados de tela**: carregando, vazio, erro e pronto. Desenhe todos.
- **Core Web Vitals**: LCP ≤ 2,5 s, INP ≤ 200 ms, CLS ≤ 0,1, no percentil 75 de usuários reais.
- **Acessibilidade** é requisito: teclado, foco visível, nomes acessíveis, contraste.

## Exemplo

Busca enquanto digita, sem mostrar resposta velha. É a corrida mais comum em interfaces:

```js run
import assert from 'node:assert/strict';

/** Só a chamada mais recente pode publicar resultado; as anteriores são canceladas. */
function latest(fn) {
  let current;
  return async (...args) => {
    current?.abort();
    const mine = (current = new AbortController());
    try {
      const value = await fn(...args, mine.signal);
      return mine === current ? { status: 'ok', value } : { status: 'stale' };
    } catch (error) {
      if (mine !== current) return { status: 'stale' };
      return { status: 'error', error };
    }
  };
}

const delays = { a: 30, ab: 5 };
const search = latest(async (term, signal) => {
  await new Promise((r) => setTimeout(r, delays[term] ?? 1));
  if (term === 'falha') throw new Error('rede');
  return signal.aborted ? 'ignorado' : `resultados de ${term}`;
});

const [first, second] = await Promise.all([search('a'), search('ab')]);
assert.deepEqual(first, { status: 'stale' }); // chegou depois, mas é velha
assert.deepEqual(second, { status: 'ok', value: 'resultados de ab' });
assert.equal((await search('falha')).status, 'error');
```

Um componente com os quatro estados:

```tsx
function Scores({ state, retry }: { state: State; retry: () => void }) {
  if (state.kind === 'loading') return <p role="status">Carregando ranking…</p>;
  if (state.kind === 'error') return <p role="alert">Sem conexão. <button onClick={retry}>Tentar de novo</button></p>;
  if (state.scores.length === 0) return <p>Ninguém pontuou ainda. Jogue uma partida para abrir o ranking.</p>;
  return <ol>{state.scores.map((s) => <li key={s.id}>{s.player}: {s.points}</li>)}</ol>;
}
```

## Padrões recomendados

- `key` estável vinda do dado, nunca o índice em lista que muda.
- `useEffect` só para sincronizar com algo externo, com função de limpeza. Valor derivado se calcula na renderização.
- Estado de filtro e aba na URL: o botão voltar e o link compartilhado funcionam.
- Imagens no tamanho certo, com dimensões declaradas; código pesado carregado sob demanda.
- No Next.js 16, leia a documentação da versão instalada em `node_modules/next/dist/docs/`: as APIs mudam entre versões.

## Erros comuns

- Copiar *props* para o estado e dessincronizar.
- `NEXT_PUBLIC_*` ou `VITE_*` com segredo: vai para o navegador.
- Erro de hidratação por usar data, aleatório ou `window` na primeira renderização.
- Atualização otimista sem desfazer quando o servidor recusa.
- Desabilitar o botão sem dizer por quê, ou confiar só nele para evitar envio duplo.

## Limitações

Lighthouse é laboratório; valide com dados de campo. WebView de celular barato tem CPU 5 a 10 vezes mais lenta que a do notebook: teste com limitação de CPU e em aparelho real.

## Referências

- [React](https://react.dev/learn) · [You Might Not Need an Effect](https://react.dev/learn/you-might-not-need-an-effect) · [Next.js](https://nextjs.org/docs)
- [Web Vitals](https://web.dev/articles/vitals) · [ARIA Authoring Practices](https://www.w3.org/WAI/ARIA/apg/) · [Tailwind CSS](https://tailwindcss.com/docs)
