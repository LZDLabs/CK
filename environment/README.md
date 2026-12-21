# Ambientes

Escolha onde trabalhar. Em qualquer opção, o primeiro comando é `scripts/doctor.sh`.

| Ambiente | Serve para | Situação |
|---|---|---|
| [Linux](linux/README.md) | Tudo, menos build e teste de Windows | Testado em Ubuntu 24.04 x86_64 |
| [Docker](docker/README.md) | Isolar ou reproduzir | Três imagens testadas |
| [Windows](windows/README.md) | MSVC e mods de Windows | C++ testado na CI; instalador não |
| [Android](android/README.md) | SDK, NDK, aparelho e Termux | Builds testados, sem aparelho |
| [Geode](geode/README.md) | Mods de Geometry Dash | Android64 compilado |
| [Alpine](alpine/README.md) | Binários musl e imagens pequenas | Testado na CI |
| [ARM64](arm64/README.md) | Compilar e testar aarch64 | Testado com QEMU |
| [x86_64](x86_64/README.md) | Arquitetura de referência | Testado |

## O que cada tarefa precisa

| Tarefa | Instalação | Disco aproximado |
|---|---|---|
| C/C++ | `linux.sh` | 1 GB |
| Web e backend | Node 22 | 0,5 GB |
| APK e AAB | `linux.sh --jdk` + `android-sdk.sh` | 2 GB |
| Mod Geode | anterior + `--ndk` + `geode.sh` | 6 GB |
| Godot | `godot.sh` (+ `--templates`) | 0,2 GB (+ 1 GB) |

SDKs vêm de fontes oficiais no momento da instalação; nenhum binário deles fica no Git.
