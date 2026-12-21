# Fluxo de debugging

```text
relato → triagem → reproduzir → causa → correção + teste → entrega → acompanhamento
```

## 1. Triagem

| Pergunta | Muda o quê |
|---|---|
| Há perda de dados, dinheiro ou vazamento? | Contenha primeiro: desligue a função, volte a versão |
| Quantas pessoas e quais versões? | Prioridade |
| Começou depois de quê? | Primeiro suspeito |

## 2. Pedido de informação ao usuário

```text
Versão do app/mod: …     Aparelho e sistema: …
O que fez, passo a passo: …
O que esperava / o que aconteceu: …
Acontece sempre? …       Log ou vídeo: …
```

Peça para remover números de telefone, tokens e nomes antes de enviar o log.

## 3. Investigação e correção

Siga a skill [debug-sistematico](../skills/debug-sistematico/SKILL.md) e o papel [Debugging](../agents/debugging.md).

## 4. Entrega

Correção urgente sai da **tag publicada**, não da branch em desenvolvimento, e depois volta para as outras linhas. Use o fluxo de [release](release.md).

## 5. Depois de um incidente

Escreva em meia página: o que houve, linha do tempo, causa, por que os testes não pegaram e uma ação que impede a repetição. Sem procurar culpados.

## Pontos de parada

Depuração em produção que altera dados, e qualquer comunicado aos usuários.
