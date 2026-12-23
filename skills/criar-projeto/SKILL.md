---
name: criar-projeto
description: Cria um projeto novo a partir dos templates testados, com documentação e verificação desde o início. Use ao começar app, mod, API, site ou jogo.
---

# Criar um projeto

1. Escolha o template na [lista](../../templates/README.md).
2. Copie para **fora** deste repositório, sem artefatos:

```bash
cp -r templates/web ~/meu-projeto && cd ~/meu-projeto && rm -rf node_modules dist build && git init -b main
```

3. Troque os identificadores: nome do pacote, `applicationId`, ID do mod, título. `grep -rn 'template' .` acha os restantes.
4. Rode o build e os testes **antes** de mudar qualquer regra. É a sua linha de base.
5. Traga `.gitignore`, `.editorconfig` e a CI. Mantenha as actions fixadas por SHA.
6. Escreva um README com: para que serve, como rodar, como testar.
7. Projeto que vai durar: mantenha nele `KNOWN_ISSUES.md`, `CHANGELOG.md` e `NEXT_STEPS.md`, para outro agente poder continuar.

## Decisões que custam caro depois

- `applicationId` e ID do mod não mudam após publicar.
- Onde ficam os dados do usuário e quem pode lê-los.
- Licença. Sem arquivo de licença, ninguém tem permissão de usar.

## Pronto quando

Uma pessoa nova clona, segue o README e vê os testes passarem.
