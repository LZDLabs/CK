---
name: medir-performance
description: Encontra gargalos com profiler e comprova melhorias com medições comparáveis. Use quando algo está lento, consome memória demais ou perde quadros.
---

# Medir performance

1. Defina o alvo: métrica, carga, aparelho. Exemplo: "p95 do login abaixo de 300 ms com 50 usuários".
2. Meça a linha de base cinco vezes, em build otimizado. Guarde mediana e p95.
3. Rode o profiler do ambiente (tabela em [Performance](../../knowledge/qualidade/performance.md)).
4. Ataque o maior item primeiro: ida ao banco ou à rede, algoritmo, alocação e por último instrução.
5. Mude **uma** coisa e repita a medição no mesmo cenário.
6. Ganho menor que a variação entre execuções não é ganho. Desfaça.
7. Confirme que o resultado continua correto: rode os testes.

```text
Antes: p50 41 ms, p95 88 ms | Depois: p50 9 ms, p95 15 ms
Comando: … | Máquina: … | Commits: a1b2c3 → d4e5f6
```

## Pronto quando

Há números de antes e depois, no mesmo ambiente, com o comando para repetir. FPS medido em desktop não vale como resultado de celular.
