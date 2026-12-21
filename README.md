# LZ AI Development Environment

Ambiente de desenvolvimento reutilizável da LZD Labs: conhecimento, procedimentos, scripts, templates testados e a memória dos projetos. Foi feito para que **outro agente de IA**, ou uma pessoa, assuma o trabalho sem depender da conversa em que ele nasceu.

## Comece aqui

| Você é | Leia |
|---|---|
| Um agente de IA | [AGENT_ONBOARDING.md](AGENT_ONBOARDING.md) |
| O GPT-6 | [GPT6_SETUP.md](GPT6_SETUP.md) |
| Uma pessoa | Esta página e a [instalação](docs/INSTALLATION.md) |

```bash
git clone https://github.com/LZDLabs/CK.git && cd CK
scripts/doctor.sh                  # o que existe, o que falta e como corrigir
scripts/install/linux.sh --all     # Debian ou Ubuntu
scripts/validate.sh                # confere documentação, exemplos e templates
```

## O que há em cada pasta

| Pasta | Conteúdo |
|---|---|
| [knowledge/](knowledge/README.md) | 35 guias técnicos com exemplos executáveis |
| [skills/](skills/README.md) | 14 procedimentos, um por tarefa |
| [agents/](agents/README.md) | Papéis: Coding, Debugging, Architect, Reviewer, Testing, Project Manager |
| [workflows/](workflows/README.md) | Fluxos do pedido à entrega |
| [projects/](projects/README.md) | GeoBR Mod, PulseBreak, Knockout, Togi Bot e LZ Labs |
| [environment/](environment/README.md) | Linux, Windows, Android, Alpine, ARM64, x86_64, Docker e Geode |
| [toolchains/](toolchains/README.md) | Versões, compatibilidade e fontes oficiais |
| [build-system/](build-system/README.md) | Build e verificação de artefatos |
| [templates/](templates/README.md) | Sete projetos iniciais |
| [scripts/](scripts/README.md) | Doctor, instaladores e validação |
| [tests/](tests/README.md) | Verificações do próprio repositório |
| [docs/](docs/README.md) | Situação, segurança, compatibilidade e problemas comuns |

## Tarefas comuns

```bash
build-system/cpp.sh templates/cpp-cmake --sanitize address
build-system/cpp.sh templates/cpp-cmake --arch arm64
build-system/android.sh templates/android-kotlin --test --apk-debug --aab
build-system/geode.sh templates/cpp-geode-mod
```

## O que isto não é

Não contém pesos, capacidades internas nem o ambiente proprietário de nenhum modelo. São ferramentas públicas, métodos documentados e estado de projeto. Também não dá a um modelo acesso a terminal: isso depende do produto em que ele roda.

O que foi testado, o que só foi documentado e o que está pendente aparece em [docs/STATUS.md](docs/STATUS.md).

## Licença

O dono ainda não escolheu uma licença. Sem ela, o conteúdo pode ser lido, mas não há permissão automática para redistribuir.
