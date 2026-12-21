# Fluxo de testes

## Este repositório

```bash
scripts/validate.sh --quick     # segundos: sintaxe, links, credenciais
scripts/validate.sh             # completo: exemplos e templates
scripts/validate.sh --strict    # também falha se algo foi pulado
```

"PULADO" não é "PASSOU": instale a ferramenta indicada ou relate a lacuna.

## Um projeto

1. **Rápidos primeiro:** tipos, lint, unidade.
2. **Integração:** banco real descartável, servidor local.
3. **Artefato:** gere o pacote e use `build-system/verify-artifact.sh`.
4. **Ponta a ponta:** os poucos fluxos que não podem quebrar.
5. **Manual:** roteiro em aparelho, com modelo, sistema e versão anotados.
6. Atualize o `TESTING.md` do projeto com data e comando.

## Quando um teste falha

| Situação | Ação |
|---|---|
| Falhava antes da mudança | Registre; corrija só se estiver no escopo |
| Passou a falhar | A mudança está errada até prova em contrário |
| Falha às vezes | É defeito: siga o fluxo de [debugging](debugging.md) |
| O teste está errado | Corrija-o em commit próprio, com explicação |

## Pontos de parada

Teste que escreve em **servidor real**, gasta dinheiro ou envia mensagem a pessoas. Os arquivos `live_*` do GeoBR estão nesse grupo.
