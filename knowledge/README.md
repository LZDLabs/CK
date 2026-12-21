# Biblioteca de conhecimento

Cada guia tem as mesmas seções: Conceitos, Exemplo, Padrões recomendados, Erros comuns, Limitações e Referências. Não leia tudo: abra só o guia da tarefa.

Os exemplos marcados com `run` são executados por `python3 tests/run_snippets.py`. Os demais são ilustrativos, e o texto diz quando foram compilados ou testados de outra forma. Para o passo a passo de uma tarefa, veja as [skills](../skills/README.md).

## Linguagens

| Guia | Assunto |
|---|---|
| [C](linguagens/c.md) | memória, contratos e sanitizers |
| [C++](linguagens/cpp.md) | RAII, C++20/23, CMake |
| [JavaScript e TypeScript](linguagens/javascript-typescript.md) | módulos, tipos, assincronia |
| [Python](linguagens/python.md) | tipagem, pacotes, automação |
| [Java e Kotlin](linguagens/java-kotlin.md) | JVM, corrotinas, Gradle |
| [C#](linguagens/csharp.md) | .NET, async, nulabilidade |
| [Rust](linguagens/rust.md) | posse, erros, Cargo |
| [HTML e CSS](linguagens/html-css.md) | semântica, layout, acessibilidade |
| [SQL](linguagens/sql.md) | consultas, transações, índices |
| [Shell scripting](linguagens/shell.md) | Bash robusto |

## Fundamentos

| Guia | Assunto |
|---|---|
| [Algoritmos e estruturas de dados](fundamentos/algoritmos-e-estruturas.md) | complexidade e escolha de estrutura |
| [Engenharia de software](fundamentos/engenharia-de-software.md) | requisitos, decisões, dívida |
| [Design patterns](fundamentos/design-patterns.md) | padrões úteis e quando evitar |
| [Arquitetura de software](fundamentos/arquitetura.md) | limites, camadas, consistência |
| [Programação orientada a objetos](fundamentos/orientacao-a-objetos.md) | encapsulamento, composição |
| [Programação funcional](fundamentos/programacao-funcional.md) | funções puras e imutabilidade |
| [Concorrência e paralelismo](fundamentos/concorrencia.md) | corridas, travas, filas |
| [Sistemas operacionais](fundamentos/sistemas-operacionais.md) | processos, memória, arquivos, sinais |

## Web e dados

| Guia | Assunto |
|---|---|
| [APIs REST](web/apis-rest.md) | contratos HTTP, idempotência |
| [WebSockets](web/websockets.md) | tempo real e reconexão |
| [Backend](web/backend.md) | validação, falhas, operação |
| [Frontend](web/frontend.md) | estado, renderização, acessibilidade |
| [Bancos de dados](web/bancos-de-dados.md) | modelagem, índices, migrações |

## Aplicações

| Guia | Assunto |
|---|---|
| [Desenvolvimento mobile (Android)](aplicacoes/android.md) | ciclo de vida, publicação, WebView |
| [Desenvolvimento de jogos](aplicacoes/jogos.md) | passo fixo, rede, Godot |
| [Mods de Geometry Dash com Geode](aplicacoes/geode-mods.md) | mods de Geometry Dash |
| [Supabase](aplicacoes/supabase.md) | RLS, RPC, Edge Functions |
| [Bots de WhatsApp com Baileys](aplicacoes/bots-whatsapp.md) | Baileys e sessões |

## Qualidade e operação

| Guia | Assunto |
|---|---|
| [Git](qualidade/git.md) | histórico, recuperação, bisect |
| [CI/CD](qualidade/ci-cd.md) | GitHub Actions e entrega |
| [Testes](qualidade/testes.md) | níveis, propriedades, determinismo |
| [Segurança](qualidade/seguranca.md) | ameaças, validação, segredos |
| [Performance e profiling](qualidade/performance.md) | medição e profiling |
| [Debugging](qualidade/debugging.md) | método e crashes nativos |
| [Engenharia reversa responsável](qualidade/engenharia-reversa.md) | análise responsável de binários |

## Como acrescentar um guia

1. Copie a estrutura de seções de um guia existente.
2. Prefira um exemplo curto que **verifica** algo e marque-o com `run`.
3. Cite a fonte oficial em Referências e a linha neste índice.
4. Rode `python3 tests/check_docs.py && python3 tests/run_snippets.py`.
