# Geode

Ambiente para compilar mods de Geometry Dash para **Android ARM64** em Linux x86_64, sem o jogo instalado.

## Instalar

```bash
scripts/install/linux.sh --jdk
scripts/install/android-sdk.sh --ndk
scripts/install/geode.sh                      # CLI + SDK + loader da versão padrão
export GEODE_SDK="$HOME/.geode/sdk"
scripts/doctor.sh --profile geode
build-system/geode.sh templates/cpp-geode-mod
```

## Várias versões ao mesmo tempo

Cada versão do SDK fica em uma pasta. O GeoBR para GD 2.2091 usa a 6.0.0:

```bash
scripts/install/geode.sh --version 6.0.0 --dir "$HOME/geode/6.0.0"
GEODE_SDK="$HOME/geode/6.0.0" build-system/geode.sh PROJETO --out build/gd2209
```

Nunca reaproveite a pasta de build entre versões.

## Dependências entre mods

`geode.sh --dep outro.geode` extrai o pacote em `<build>/geode-deps/ID/`. O CMake do projeto declara o ID como externo, e o CLI deixa de procurar o perfil do jogo:

```cmake
setup_geode_mod(${PROJECT_NAME} EXTERNALS geobr.gdps:1.0.3)
```

## Qual NDK é usado

Os scripts preferem a versão fixada em `versions.env`, mesmo que o sistema defina `ANDROID_NDK_HOME` com outra (os runners do GitHub fazem isso). Para forçar um NDK, use `LZ_NDK_HOME=/caminho`.

## O que o instalador resolve

- `geode sdk install-binaries` pede um perfil com o jogo. O script baixa o loader do release oficial, confere o hash da versão fixada e o coloca em `bin/VERSÃO/`.
- O CLI recusa SDK em repositório Git de outro dono; em contêiner, use `git config --system --add safe.directory CAMINHO`.

## Limites

- Só Android64 foi compilado. Android32, Windows, macOS e iOS não foram.
- Compilar não testa o mod. Instale no aparelho e siga o roteiro manual do projeto.
- O SDK avisa que o índice oficial rejeita mods feitos majoritariamente por IA. Detalhes em [mods Geode](../../knowledge/aplicacoes/geode-mods.md).

Fontes: [Documentação](https://docs.geode-sdk.org/), [SDK](https://github.com/geode-sdk/geode), [CLI](https://github.com/geode-sdk/cli).
