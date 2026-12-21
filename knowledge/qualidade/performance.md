# Performance e profiling

## Conceitos

- **Meça, mude uma coisa, meça de novo.** Intuição sobre gargalo erra com frequência.
- **Latência × vazão**: melhorar uma pode piorar a outra. Olhe percentis (p50, p95, p99), não a média.
- **Onde o tempo vai**: CPU, espera por I/O, trava, GC ou GPU. Cada um pede uma ferramenta.
- **Ordens de grandeza**: L1 ≈1 ns · RAM ≈100 ns · SSD ≈100 µs · mesma região ≈1 ms · outro continente ≈150 ms. Uma ida ao banco custa mais que quase todo laço.
- **Primeiro o algoritmo, depois as alocações, por último a microotimização.**

## Exemplo

Comparação honesta: aquecimento, ordem alternada, mediana e conferência do resultado.

```js run
import assert from 'node:assert/strict';

function compare(variants, input, { warmup = 20, rounds = 41 } = {}) {
  const names = Object.keys(variants), times = Object.fromEntries(names.map((n) => [n, []]));
  const expected = JSON.stringify(variants[names[0]](input));
  for (const n of names) {
    assert.equal(JSON.stringify(variants[n](input)), expected, `${n} dá outro resultado`);
    for (let i = 0; i < warmup; i++) variants[n](input); // deixa o JIT otimizar
  }
  let sink = 0; // usa o resultado; senão o compilador pode eliminar o trabalho
  for (let r = 0; r < rounds; r++) {
    for (const n of r % 2 ? names : names.toReversed()) { // alternar dilui GC e variação de clock
      const t = performance.now();
      sink += variants[n](input).length;
      times[n].push(performance.now() - t);
    }
  }
  assert.ok(sink > 0);
  const quantile = (xs, q) => xs.toSorted((a, b) => a - b)[Math.floor(q * (xs.length - 1))];
  return Object.fromEntries(names.map((n) => [n, { p50: quantile(times[n], 0.5), p95: quantile(times[n], 0.95) }]));
}

const ids = Array.from({ length: 4000 }, (_, i) => (i * 7919) % 3000);
const result = compare({
  quadratico: (xs) => xs.filter((x, i) => xs.indexOf(x) === i),
  set: (xs) => [...new Set(xs)],
}, ids);
assert.ok(result.set.p50 * 3 < result.quadratico.p50, JSON.stringify(result));
```

Ferramenta por sintoma:

| Sintoma | Linux/C++ | Node | Android | Godot |
|---|---|---|---|---|
| CPU alta | `perf record -g` + `perf report` | `node --cpu-prof` | Perfetto, Android Studio | Profiler; `TIME_PROCESS` |
| Memória cresce | Valgrind (`massif`), ASan | `--heap-prof`, heap snapshot | Memory Profiler, LeakCanary | `OBJECT_NODE_COUNT` |
| Lento com CPU baixa | `strace -c -f`, `ss` | OpenTelemetry | StrictMode | latência de rede |
| Quadros perdidos | n/a | aba Performance | `dumpsys gfxinfo` | chamadas de desenho, GPU |
| Banco | `EXPLAIN (ANALYZE, BUFFERS)`, `pg_stat_statements` | idem | idem | idem |

## Padrões recomendados

- Defina a meta com número: "p95 abaixo de 200 ms com 100 usuários", "60 FPS no aparelho X por 10 minutos".
- Meça build otimizado, com dados de tamanho real, na máquina ou no aparelho alvo.
- Agrupe I/O, elimine N+1, faça cache do que é caro e muda pouco.
- C++: memória contígua, `reserve`, passagem por referência, `-O2`; LTO e PGO por último.
- Registre a medição no commit: antes, depois, ambiente e comando.

## Erros comuns

- Otimizar o que representa 2% do tempo.
- Medir em Debug ou com sanitizer.
- Cache sem limite: é vazamento de memória com outro nome.
- Paralelizar com trava disputada: fica mais lento.
- Publicar só a melhor execução.

## Limitações

Microbenchmark não prevê o sistema inteiro. Máquina virtual e notebook variam com vizinhos e temperatura. `perf` exige permissão do kernel e **não** está instalado neste ambiente.

## Referências

- [Brendan Gregg: método USE](https://www.brendangregg.com/usemethod.html) · [perf](https://perfwiki.github.io/main/) · [Node: profiling](https://nodejs.org/en/learn/getting-started/profiling)
- [Perfetto](https://perfetto.dev/docs/) · [Godot: otimização](https://docs.godotengine.org/en/4.4/tutorials/performance/index.html) · [Valgrind](https://valgrind.org/docs/manual/manual.html)
