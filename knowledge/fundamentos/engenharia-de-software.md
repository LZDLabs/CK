# Engenharia de software

## Conceitos

- **Software é custo contínuo**: a maior parte do trabalho é ler, corrigir e mudar. Otimize para quem vem depois, inclusive outro agente.
- **Requisito × solução**: "botão que exporta CSV" é solução; "o contador precisa dos dados no Excel" é requisito.
- **Acoplamento e coesão**: o que muda junto fica junto; o resto conversa por uma interface pequena.
- **Dívida técnica** é um empréstimo: válida se registrada, com motivo e gatilho para pagar.
- **Pronto** significa testado, revisado, documentado e implantável, não "funciona aqui".
- **Reversibilidade**: decida rápido o que dá para desfazer, e com cuidado o que não dá (formato de dados, API pública, `applicationId`, chave de assinatura).

## Exemplo

Mudança grande dividida em passos que podem ir ao ar sozinhos. Caso: renomear a coluna `nick` para `username` sem parar o sistema.

| Passo | Banco | Código | Dá para voltar? |
|---|---|---|---|
| 1. Expandir | cria `username`, nula | grava nas duas | sim |
| 2. Preencher | copia em lotes | igual | sim |
| 3. Trocar leitura | `username` vira `NOT NULL` | lê `username`, grava nas duas | sim |
| 4. Contrair | nada | para de usar `nick` | sim |
| 5. Remover | apaga `nick` | nada | **não**: só após backup e um ciclo de versões |

Aplicativos móveis alongam o passo 4: versões antigas ficam instaladas por meses. Registre a versão mínima aceita antes de contrair.

Registro de decisão (ADR), curto o bastante para ser escrito:

```markdown
# ADR 003: fila em SQLite em vez de Redis
Estado: aceita (2026-12-21)
Contexto: um processo só, 50 tarefas/min, hospedagem sem serviços extras.
Decisão: tabela `jobs` com reserva por UPDATE … RETURNING.
Consequências: sem infraestrutura nova; não escala para vários servidores.
Rever quando: houver mais de um processo consumidor.
```

## Padrões recomendados

- Fatias verticais finas: uma função completa de ponta a ponta vale mais que três camadas pela metade.
- Mudança pequena, com um objetivo. Refatoração e mudança de comportamento em commits separados.
- Remova código morto; o Git guarda a história.
- Automatize o que já foi feito três vezes à mão.
- Relate com evidência: comando executado, resultado e o que **não** foi testado.

## Erros comuns

- Reescrever do zero por antipatia ao código, perdendo correções acumuladas.
- Abstrair no primeiro caso. Espere o terceiro.
- Estimar só a programação e esquecer teste, revisão, migração e publicação.
- Documentar o "como" óbvio e omitir o "porquê".
- Corrigir o sintoma em vários lugares em vez da causa em um.

## Limitações

Processo não substitui conhecimento do domínio. Práticas de equipes grandes (muitos ambientes, comitês, microserviços) pesam mais do que ajudam em projeto de uma pessoa.

## Referências

- [Software Engineering at Google (livro aberto)](https://abseil.io/resources/swe-book) · [SWEBOK](https://www.computer.org/education/bodies-of-knowledge/software-engineering)
- [ADR](https://adr.github.io/) · [Parallel change](https://martinfowler.com/bliki/ParallelChange.html) · [SemVer](https://semver.org/lang/pt-BR/)
