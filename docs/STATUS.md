# Situação

Conferida em **21/12/2026**, em Ubuntu 24.04 x86_64, num contêiner em nuvem sem jogo, aparelho nem Windows.

## Etiquetas

| Etiqueta | Significa |
|---|---|
| **Testado** | Executado, e o resultado foi visto |
| **Simulado** | Executado com emulação ou substituto |
| **Compilado** | Artefato gerado e verificado, nunca executado |
| **Documentado** | Escrito com base em fonte oficial ou no código, sem execução |
| **Não testado** | Existe, mas ninguém rodou |
| **Pendente** | Ainda não existe |

## Este repositório

| Item | Situação | Evidência |
|---|---|---|
| `doctor.sh` | Testado | Perfis e JSON; casos bons e ruins em `tests/test_scripts.sh` |
| `validate.sh` | Testado | Todos os passos aprovados, com actionlint |
| 32 exemplos executáveis | Testado | `python3 tests/run_snippets.py` |
| `install/linux.sh` | Testado | Na construção da imagem Ubuntu |
| `install/android-sdk.sh`, `geode.sh`, `godot.sh` | Testado | Instalação em pastas novas, inclusive os modelos do Godot; depois, builds com SDK, NDK e Geode |
| `install/windows.ps1` | Não testado | Só a simulação (`-DryRun`) rodou, na CI |
| Template C++: GCC, Clang, estática, compartilhada | Testado | Com ASan, UBSan e TSan |
| Template C++ ARM64 | Simulado | QEMU |
| Template Android | Compilado | APK debug e release, AAB, testes de unidade e lint; release sem assinatura |
| Template Geode | Compilado | `.geode` ARM64 com SDK 6.1.0 e NDK r29 |
| Template backend | Testado | 5 testes |
| Template web | Testado | 7 testes e build |
| Template Supabase, SQL | Testado | PostgreSQL 17 em contêiner |
| Template Supabase, Edge Function | Não testado | Sem Supabase real |
| Template Godot | Testado | 5 verificações sem tela |
| Imagem Docker `base` | Testado | Build ASan e ARM64 dentro dela, sem rede |
| Imagem Docker `full` | Testado | 7,3 GB; mod Geode e APK compilados dentro dela por usuário comum, com rede |
| Imagem Alpine | Testado | Job `docker` da CI: imagem e template C++ sem rede |
| Template C++ no Windows, MSVC | Testado | Job `windows` da CI; 2 de 2 testes |
| Workflows `CI` e `Builds Android e Geode` | Testado | [Execução](https://github.com/LZDLabs/CK/actions/runs/50897666504) e [builds](https://github.com/LZDLabs/CK/actions/runs/50897666507) aprovados em 21/12/2026 |
| Análise de dependências em PR | Não testado | Só roda em pull request |
| Workflow de release | Não testado | Nenhuma tag criada |
| Links externos | Parcial | 204 endereços: 29 responderam; 14 do GitHub recusaram o acesso automático e 161 ficaram fora do alcance da rede |

## Projetos

| Projeto | Testado | Compilado | Não testado |
|---|---|---|---|
| GeoBR | Testes de host; uma verificação falha | 1.17.2 para Android64 | Jogo, Windows, linha 2.2081 |
| PulseBreak | 281 testes, tipos, build web | AAB e APK com chave descartável | Aparelho, compras, anúncios |
| Knockout | Compilação, servidor e conexão ao lobby | APK debug, servidor | Aparelho, partida completa em rede |
| Togi Bot | Instalação, banco, 173 comandos | n/a | WhatsApp, IA, contêiner |
| LZ Labs | Lint e build | n/a | Navegador, site publicado |

## Pendente

- Licença deste repositório: decisão do dono.
- Servidor MCP para agentes sem terminal: só o contrato está documentado.
- CI nos repositórios do GeoBR, PulseBreak, Knockout e LZ Labs.
- iOS e macOS: fora do escopo.

As pendências de cada projeto estão no `NEXT_STEPS.md` dele. Quem testar algo novo atualiza esta página com data e comando.
