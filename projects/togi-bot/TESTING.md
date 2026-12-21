# Testes do Togi Bot

## Executado em 21/12/2026

| Verificação | Resultado |
|---|---|
| Sintaxe de todos os arquivos JavaScript | Passou |
| Adaptador SQLite | Passou |
| Carga dos comandos | 173 comandos, 414 nomes |
| Conexão, grupos, mídia, IA | **Não testado**: exige número e chaves |

A CI do projeto confere sintaxe e adaptador SQLite. Não há testes de comportamento.

## Por onde começar

As regras de economia são o melhor primeiro alvo: envolvem saldo, são puras e não dependem do WhatsApp.

1. Transferir: valor negativo, zero, maior que o saldo, para si mesmo, com casas decimais.
2. Prêmio diário: duas chamadas ao mesmo tempo, virada do dia no fuso do Brasil.
3. Permissão: cada comando administrativo com usuário comum.
4. Mensagem repetida: o mesmo ID não executa duas vezes.

Use banco temporário (`DATABASE_PATH` em pasta nova) e um objeto que imita o envio de mensagens. Depois, roteiro manual em um grupo de teste.
