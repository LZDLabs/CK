# Compatibilidade

**T** testado · **C** pela CI (veja a aba Actions) · **D** documentado, não testado · **N** não funciona

| Tarefa | Ubuntu 24.04 x86_64 | Windows 11 | Alpine | Linux ARM64 | macOS | Termux |
|---|---|---|---|---|---|---|
| Doctor e scripts | T | D (WSL2) | D | D | D (Bash 4.4+) | D |
| C/C++ | T | C (MSVC) | C | D | D | D |
| Compilar para ARM64 | T | D (WSL2) | N | nativo | D | nativo |
| Web e backend Node | T | D | D | D | D | D |
| APK e AAB | T | D | N | N | D | N |
| Geode Android64 | T | D | N | N | D | N |
| Godot headless | T | D | N | D | D | N |
| Testes Supabase | T (Docker) | D | N | D | D | N |

Os instaladores são para Debian, Ubuntu e Alpine. Em outros sistemas, instale pelas fontes de [toolchains](../toolchains/README.md) e use o doctor para conferir.

## Recursos da máquina

| Uso | RAM | Disco livre |
|---|---|---|
| Web, C/C++ | 4 GB | 5 GB |
| Android | 8 GB | 10 GB |
| Geode ou tudo | 8 a 16 GB | 20 GB |

O Clang consome memória por processo. Se o build do Geode for encerrado sem explicação, limite o paralelismo com `CMAKE_BUILD_PARALLEL_LEVEL=2`. Os valores são estimativas, não medições.

## Produtos

| Alvo | Mínimo |
|---|---|
| Template Android | veja `minSdk` em `templates/android-kotlin/app/build.gradle.kts` |
| PulseBreak | Android 7 (API 24) |
| Knockout | Android 5 (API 21), segundo a documentação do projeto |
| GeoBR | Android ARM64, na versão exata do GD |
