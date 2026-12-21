# Algoritmos e estruturas de dados

## Conceitos

| Estrutura | Busca | Inserção | Use quando |
|---|---|---|---|
| Array dinâmico | O(n); O(1) por índice | O(1) amortizado no fim | Padrão: memória contígua, amiga do cache |
| Hash | O(1) médio, O(n) no pior caso | O(1) médio | Procurar por chave, sem ordem |
| Árvore balanceada / B-tree | O(log n) | O(log n) | Ordem, intervalos; índices de banco |
| Heap | O(1) para o mínimo | O(log n) | Fila de prioridade, top-k, Dijkstra |
| Deque / buffer circular | O(1) nas pontas | O(1) | Fila, janela deslizante |
| Union-find | ≈O(1) | ≈O(1) | Conectividade, componentes |

- **Big-O ignora constantes.** Para dezenas de itens, varrer um array costuma ganhar de um hash. Meça.
- **Técnicas**: dois ponteiros, janela deslizante, prefixos somados, busca binária na resposta, dividir e conquistar, programação dinâmica, guloso (só com prova de que funciona).
- **Limites práticos** (≈10⁸ operações simples por segundo): n ≤ 20 aceita 2ⁿ; n ≤ 5.000 aceita n²; n ≤ 10⁶ pede n log n.

## Exemplo

```python run
import heapq
from bisect import bisect_left


def dijkstra(graph: dict[str, list[tuple[str, int]]], start: str) -> dict[str, int]:
    """Menor distância com pesos NÃO negativos. O((V + E) log V)."""
    dist = {start: 0}
    heap = [(0, start)]
    while heap:
        d, node = heapq.heappop(heap)
        if d > dist[node]:
            continue  # entrada velha: já achamos caminho melhor
        for nxt, weight in graph.get(node, ()):
            nd = d + weight
            if nd < dist.get(nxt, float("inf")):
                dist[nxt] = nd
                heapq.heappush(heap, (nd, nxt))
    return dist


def longest_increasing(values: list[int]) -> int:
    """tails[i] = menor final possível de uma subsequência de tamanho i + 1. O(n log n)."""
    tails: list[int] = []
    for v in values:
        i = bisect_left(tails, v)
        tails[i:i + 1] = [v]
    return len(tails)


def first_true(lo: int, hi: int, ok) -> int:
    """Menor x em [lo, hi) com ok(x), supondo falso…falso verdadeiro…verdadeiro; hi se não houver."""
    while lo < hi:
        mid = (lo + hi) // 2
        if ok(mid):
            hi = mid
        else:
            lo = mid + 1
    return lo


g = {"a": [("b", 7), ("c", 2)], "c": [("b", 3), ("d", 8)], "b": [("d", 1)]}
assert dijkstra(g, "a") == {"a": 0, "c": 2, "b": 5, "d": 6}
assert longest_increasing([5, 1, 4, 2, 3, 9]) == 4
# Busca na resposta: menor capacidade que entrega tudo em até 3 viagens (na ordem).
loads = [4, 2, 5, 1, 6]
def trips(cap: int) -> int:
    n, used = 1, 0
    for w in loads:
        if used + w > cap:
            n, used = n + 1, 0
        used += w
    return n
assert first_true(max(loads), sum(loads) + 1, lambda c: trips(c) <= 3) == 6
```

## Padrões recomendados

- Escreva a invariante do laço no comentário; ela resolve quase todo erro de fronteira.
- Intervalos semiabertos `[início, fim)`: tamanho é `fim − início` e não há sobreposição.
- Teste contra uma versão ingênua com entradas aleatórias pequenas (*teste diferencial*).
- Use a biblioteca padrão; escreva a sua só com medição na mão.

## Erros comuns

- Dijkstra com peso negativo (use Bellman-Ford).
- Comparador inconsistente (`a < b` e `b < a`): UB em C++ e exceção em Java.
- Recursão funda demais: vire laço com pilha explícita.
- Busca binária em dados não ordenados, ou `lo = mid` que nunca termina.
- Concatenar texto em laço (O(n²)) ou `list.pop(0)` em Python (O(n)).
- Hash com chave mutável, ou entrada controlada por atacante sem hash com semente.

## Limitações

A análise assintótica não vê cache, alocação nem desvio mal previsto. Para dados maiores que a memória, o que conta é o número de acessos a disco ou rede.

## Referências

- [cp-algorithms](https://cp-algorithms.com/) · [NIST Dictionary of Algorithms](https://xlinux.nist.gov/dads/)
- [Complexidade em Python](https://wiki.python.org/moin/TimeComplexity) · [Contêineres C++](https://en.cppreference.com/w/cpp/container)
