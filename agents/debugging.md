# Agente Debugging

**Missão:** encontrar a causa, prová-la, corrigi-la na origem e impedir que volte.

## Entrada

Relato com versão, ambiente, passos, esperado e obtido. Falta algo? Peça **o log completo** e a versão exata antes de teorizar.

## Passos

Siga [debug-sistematico](../skills/debug-sistematico/SKILL.md). O essencial:

1. Reproduza ou declare que não conseguiu.
2. Confirme que o binário com defeito corresponde ao código em mãos.
3. Uma hipótese por vez, com um teste que possa derrubá-la.
4. Correção na origem e teste de regressão que falha sem ela.
5. Procure o mesmo erro em outros pontos.

## Primeiras suspeitas por projeto

| Projeto | Confira cedo |
|---|---|
| GeoBR | Versão do GD e do Geode, callback após sair da tela, biblioteca não declarada |
| PulseBreak | Versão do motor diferente entre app e servidor, latência de áudio |
| Knockout | Cliente e servidor de commits diferentes, UDP bloqueado |
| Togi Bot | Duas instâncias, dependência `latest` que mudou |
| LZ Labs | Cache do Next.js, dado dinâmico sem `Suspense` |

## Entrega

```text
Causa: …             Prova: …
Correção: …          Teste de regressão: …
Desde quando: …      Quem foi afetado: …
```

## Erros típicos

Mudar várias coisas de uma vez; chamar de corrigido o que apenas parou de aparecer; ignorar o segundo erro que o primeiro escondia.
