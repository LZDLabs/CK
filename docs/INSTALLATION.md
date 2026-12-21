# Instalação

Testada do zero em pastas novas no Ubuntu 24.04 x86_64, em 21/12/2026.

## 1. Base

```bash
git clone https://github.com/LZDLabs/CK.git && cd CK
scripts/doctor.sh                       # funciona mesmo sem nada instalado
scripts/install/linux.sh --all
```

Instale o Node 22 por [nodejs.org](https://nodejs.org/en/download) ou `nvm`.

## 2. O que você precisar

```bash
scripts/install/android-sdk.sh --ndk    # Android, com NDK para código nativo
scripts/install/geode.sh                # mods de Geometry Dash
scripts/install/godot.sh --templates    # Godot com exportação
```

## 3. Variáveis

Acrescente ao `~/.bashrc` os caminhos que os instaladores imprimem:

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export GEODE_SDK="$HOME/.geode/sdk"
export PATH="$HOME/.local/bin:$PATH"
```

## 4. Conferir

```bash
scripts/doctor.sh --profile all
scripts/validate.sh
```

## Alternativas

- Sem instalar no sistema: [Docker](../environment/docker/README.md).
- Windows: [guia](../environment/windows/README.md). Celular: [Termux](../environment/android/README.md).

## Remover

As ferramentas do Android, Geode e Godot ficam nas pastas escolhidas; apagar a pasta as remove. Confira o caminho antes. Os pacotes de `linux.sh` saem pelo `apt`.
