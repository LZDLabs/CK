# GPT-6: o que este ambiente permite

O repositório não aumenta a capacidade do modelo. Ele oferece ferramentas, procedimentos e contexto que qualquer agente pode usar **se** o produto permitir executar comandos.

## Por nível de acesso

| Tarefa | Conversa | Leitura do Git | Terminal | Terminal + aparelho do dono |
|---|---|---|---|---|
| Explicar, planejar, revisar trecho enviado | Sim | Sim | Sim | Sim |
| Revisar o projeto inteiro | Não | Sim | Sim | Sim |
| Alterar código com testes | Não | Só *patch* | Sim | Sim |
| Compilar C/C++, web, APK, `.geode`, servidor Godot | Não | Não | Sim | Sim |
| Testar regras, banco e rede local | Não | Não | Sim | Sim |
| Validar toque, som, FPS, mod no jogo, WhatsApp | Não | Não | Não | Sim |
| Publicar | Não | Não | Com autorização e credencial | Com autorização |

## O que está pronto para uso

| Necessidade | Recurso |
|---|---|
| Diagnosticar a máquina | `scripts/doctor.sh --json`, saída própria para agentes |
| Instalar toolchains | `scripts/install/` |
| Compilar e verificar | `build-system/` |
| Começar projeto | [templates](templates/README.md) |
| Seguir um método | [skills](skills/README.md) e [workflows](workflows/README.md) |
| Assumir uma função | [agents](agents/README.md) |
| Assumir um projeto seu | [Guia de passagem](GPT6_PROJECT_HANDOFF.md) |
| Aprender um tema | [knowledge](knowledge/README.md) |

## Ler o doctor como dado

```bash
scripts/doctor.sh --profile geode --json > doctor.json; echo "código $?"
python3 -m json.tool doctor.json | head -40
```

Código 0: pronto. Código 1: falta algo obrigatório, e cada item traz a correção. Código 2: uso incorreto.

## Usar as skills

O formato `SKILL.md` com `name` e `description` é reconhecido por alguns agentes. Se o seu não reconhecer, nada se perde: leia a tabela e abra o arquivo.

Limites e riscos estão em [GPT6_LIMITATIONS.md](GPT6_LIMITATIONS.md).
