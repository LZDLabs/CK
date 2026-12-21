---
name: compilar-geode
description: Compila mods Geode de Geometry Dash para Android ARM64 em Linux, com dependências, e valida o pacote .geode. Use ao mexer no GeoBR ou criar mods.
---

# Compilar mod Geode

1. Prepare:

```bash
scripts/install/linux.sh --jdk && scripts/install/android-sdk.sh --ndk && scripts/install/geode.sh
scripts/doctor.sh --profile geode
```

2. Leia `geode` e `gd` no `mod.json`. SDK, loader e versão do jogo precisam combinar; para outra versão: `scripts/install/geode.sh --version 6.0.0 --dir DIR`.
3. Compile: `GEODE_SDK=DIR build-system/geode.sh PROJETO --out PASTA_DESTA_VERSAO`.
4. Depende de outro mod? `--dep caminho/outro.geode`. O projeto precisa listar o ID em `EXTERNALS` de `setup_geode_mod`.

## Se falhar

| Sintoma | Causa provável |
|---|---|
| `no member named 'atomic_ref'` | NDK r28; use o r29 |
| `No current profile found` | O CLI procura o jogo; use `EXTERNALS` + `--dep` |
| `library "x.android64.so" not found` ao abrir o jogo | Ligou com mod fora de `dependencies` |
| `FMT` e módulos C++ | Acrescente `-- -DFMT_MODULE=OFF` |

## Pronto quando

`verify-artifact.sh` aceitou o pacote e você declarou: "compilado para Android64; **não executado no jogo**". A build de Windows exige clang-cl e o Windows SDK. Antes de enviar ao índice oficial, leia a política de IA em [mods Geode](../../knowledge/aplicacoes/geode-mods.md).
