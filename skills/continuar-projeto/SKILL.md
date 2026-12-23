---
name: continuar-projeto
description: Retoma um projeto existente sem perder decisões nem inventar estado, e entrega a próxima etapa documentada. Use ao assumir ou devolver trabalho.
---

# Continuar um projeto

## Ao assumir

1. Leia a documentação do projeto: `README.md`, `AGENTS.md`, `KNOWN_ISSUES.md` e `NEXT_STEPS.md`, se existirem.
2. Obtenha o código (os repositórios privados exigem acesso) e leia as instruções **de lá**. Em conflito, o código vence a documentação.
3. Confirme branch e versão: `git branch -a`, `git log --oneline -10`. Documentação envelhece.
4. Rode build e testes **antes** de mexer e anote falhas que já existiam.
5. Combine o escopo: uma tarefa por vez.

## Ao trabalhar

- Branch própria; não reescreva história alheia.
- Decisão registrada só muda com motivo novo, anotado ao lado da antiga.
- Coisa quebrada fora do escopo: registre, não conserte em silêncio.

## Ao devolver

1. Atualize `CHANGELOG.md`, `KNOWN_ISSUES.md` e `NEXT_STEPS.md`, com data.
2. Use as etiquetas de [STATUS](../../docs/STATUS.md).
3. Deixe a nota:

```text
Feito: …            Commit/branch: …
Verificado: comando → resultado
Não verificado: …   Riscos: …
Próximo passo: …    Bloqueio que depende do dono: …
```

## Pronto quando

Outro agente, sem esta conversa, consegue seguir só com o que está escrito e enviado ao remoto.
