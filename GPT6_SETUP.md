# GPT-6: configuração

Como dar ao GPT-6 acesso útil a este ambiente. Os nomes de produtos e telas mudam: confira na documentação oficial da OpenAI. Este arquivo foi escrito em dezembro de 2026 e **não foi testado com o GPT-6**.

## Princípio

O modelo só age pelas ferramentas que o produto oferece. Ler este repositório não cria terminal, rede nem memória. São precisas três coisas: **ler** os arquivos, **executar** comandos e **escrever** de volta no Git.

## Opção A: agente com terminal (recomendada)

Um agente de programação que rode em contêiner na nuvem ou no computador do dono, como o [Codex](https://developers.openai.com/codex).

1. Conecte o GitHub e autorize **somente** os repositórios necessários. `CK` é público; GeoBR, PulseBreak e Knockout são privados e precisam de autorização própria.
2. Script de preparação do ambiente:

```bash
scripts/install/linux.sh --all
scripts/doctor.sh --profile cpp
```

3. Para Android e Geode, acrescente `scripts/install/android-sdk.sh --ndk` e `scripts/install/geode.sh`. Reserve cerca de 6 GB de disco e libere a rede durante a instalação.
4. O agente lê [AGENTS.md](AGENTS.md) da raiz. Use a mensagem inicial abaixo.

Se a rede tiver lista de permissões, veja os domínios no [guia de toolchains](GPT6_TOOLCHAIN_GUIDE.md).

## Opção B: conversa com acesso de leitura ao GitHub

Serve para arquitetura, revisão e explicação. O modelo não compila: peça *patches* e rode `scripts/validate.sh` você mesmo ou pela CI.

## Opção C: conversa sem integração

Envie estes arquivos, nesta ordem: `AGENT_ONBOARDING.md`, a skill da tarefa e a pasta do projeto em `projects/`. Não envie `.env`, keystore nem log com dados pessoais.

## Opção D: API com ferramentas próprias

Seu programa oferece funções ao modelo e **ele** decide quando pedir; quem executa é o seu código. O mínimo:

| Função | Cuidado |
|---|---|
| `read_file(path)` | Limite à pasta do projeto, resolvendo links simbólicos |
| `apply_patch(diff)` | Mostre a diferença; trabalhe em branch |
| `run(command)` | Contêiner descartável, tempo máximo, sem segredos |

Execute dentro de `environment/docker/run.sh --no-network PASTA -- COMANDO`. Um servidor [MCP](https://modelcontextprotocol.io/) é a alternativa padronizada. Este repositório documenta o contrato, mas **não** inclui um servidor pronto.

## Mensagem inicial

```text
Você vai continuar projetos da LZD Labs. Leia AGENTS.md e AGENT_ONBOARDING.md no repositório LZDLabs/CK.
Primeiro diga quais ferramentas você tem de verdade: arquivos, terminal, rede, escrita no Git.
Se tiver terminal, rode scripts/doctor.sh e scripts/validate.sh --quick e mostre o resultado.
Depois leia projects/<projeto>/PROJECT.md, KNOWN_ISSUES.md e NEXT_STEPS.md.
Resuma o estado, aponte divergências com o código e proponha o próximo passo antes de alterar algo.
Não declare build ou teste sem executar. Tarefa: <descreva>.
```

## Conferir se deu certo

O agente deve mostrar a saída real do doctor, citar o hash do commit lido (`git rev-parse HEAD`) e conseguir abrir uma branch. Se ele descrever resultados sem saída de comando, considere que não executou.
