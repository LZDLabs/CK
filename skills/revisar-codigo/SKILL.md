---
name: revisar-codigo
description: Revisa diffs e pull requests em busca de defeitos reais, falhas de segurança e testes ausentes, com severidade e evidência. Use antes de integrar qualquer mudança.
---

# Revisar código

1. Entenda o objetivo antes do diff. Depois leia o arquivo inteiro em volta da mudança.
2. Procure nesta ordem: perda de dados → segurança → resultado errado → concorrência → compatibilidade → teste ausente → manutenção.
3. Para cada suspeita, monte o cenário: **entrada → caminho → efeito errado**. Sem cenário, vira pergunta, não defeito.
4. Rode os testes e, quando possível, reproduza o defeito.
5. Relate:

```text
[ALTA] src/shop.ts:42: compra dupla
Cenário: dois toques em 100 ms leem saldo 10 e ambos gravam 0.
Correção: update ... where balance >= price returning balance.
```

## Perguntas que mais acham defeito

- E se vier vazio, enorme, negativo, repetido ou fora de ordem?
- E se falhar no meio? Pode repetir?
- Quem mais chama isto? O cliente antigo continua funcionando?
- Este `catch` esconde o quê?
- O dado veio do usuário? Onde foi validado?
- O teste novo falharia sem a mudança?

## Pronto quando

Achados ordenados por severidade, cada um com local e cenário. Sem achados, diga o que foi verificado e o que ficou de fora. Estilo fica para o formatador.
