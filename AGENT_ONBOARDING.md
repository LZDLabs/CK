# Integração de um novo agente

Leitura de dez minutos para qualquer agente assumir o trabalho.

## 1. Descubra o que você consegue fazer

Este repositório é texto e scripts. Ele não dá ferramentas a você.

| Você tem | Modo de trabalho |
|---|---|
| Terminal e arquivos | Completo: clone, rode, teste, envie |
| Só leitura do repositório | Analise e proponha *patches*; diga que nada foi executado |
| Só conversa | Peça os arquivos necessários e entregue comandos para a pessoa rodar |

Confirme com um comando simples, como `uname -a`, em vez de supor.

## 2. Entenda a estrutura

```text
AGENTS.md        regras curtas            skills/     como fazer uma tarefa
projects/        estado de cada projeto   workflows/  sequência completa
agents/          papéis                   knowledge/  teoria e exemplos
toolchains/      versões                  docs/STATUS.md  o que é verdade hoje
```

Ordem de confiança quando houver conflito: resultado de um comando agora → código do projeto → documentos do projeto → este repositório → sua memória de treinamento.

## 3. Consulte as skills

Leia a tabela de [skills](skills/README.md), escolha **uma**, siga até "Pronto quando". Abra um guia de [knowledge](knowledge/README.md) só se faltar base.

## 4. Identifique as ferramentas e reconstrua o ambiente

```bash
scripts/doctor.sh --profile all          # cada falta vem com a correção
scripts/install/linux.sh --all
scripts/install/android-sdk.sh --ndk     # Android e Geode
scripts/install/geode.sh                 # mods
scripts/install/godot.sh --templates     # Knockout
```

Sem poder instalar? Use [Docker](environment/docker/README.md) ou a CI.

## 5. Execute builds

Use os scripts de [build-system](build-system/README.md). Eles conferem o artefato no fim. "Compilou" e "funciona" são afirmações diferentes.

## 6. Trabalhe em um projeto

1. Leia `PROJECT.md`, `ARCHITECTURE.md`, `KNOWN_ISSUES.md` e `NEXT_STEPS.md` dele.
2. Peça acesso ao repositório privado, se for o caso. Não tente contornar a falta de acesso.
3. Compare branch, versão e data com o que está escrito aqui.
4. Rode a linha de base antes de mexer.
5. Siga o fluxo de [desenvolvimento](workflows/desenvolvimento.md).

## 7. Teste mudanças

[Fluxo de testes](workflows/testes.md). Registre comando, resultado e data. Celular, Geometry Dash e WhatsApp exigem o dono: prepare um roteiro curto para ele.

## 8. Preserve decisões

As tabelas "Decisões a preservar" de cada `ARCHITECTURE.md` existem porque a alternativa já causou problema ou risco. Mudar é possível, com motivo novo escrito ao lado.

## 9. Atualize a documentação

| Mudou | Atualize |
|---|---|
| Comportamento | `CHANGELOG.md` do projeto |
| Defeito achado ou resolvido | `KNOWN_ISSUES.md` |
| Prioridade | `NEXT_STEPS.md` |
| Versão de ferramenta | `toolchains/versions.env` e a tabela |
| Algo testado pela primeira vez | [docs/STATUS.md](docs/STATUS.md) |

Rode `scripts/validate.sh --quick` antes do commit.

## 10. Entregue a outro agente

1. Tudo enviado ao remoto: o que só existe na sua máquina não existe para o próximo.
2. Nota no formato da skill [continuar-projeto](skills/continuar-projeto/SKILL.md).
3. Diferencie **testado**, **compilado**, **documentado** e **suposto**.
4. Liste o que depende do dono.

## O que sempre pede autorização

Publicar em loja, site ou canal; aplicar migração em produção; mensagens a usuários; gastos; apagar ou sobrescrever dados; reescrever histórico; tornar algo público.
