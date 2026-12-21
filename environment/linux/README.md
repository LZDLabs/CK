# Linux

Referência: **Ubuntu 24.04 x86_64**. Debian 13 deve servir, pois traz GCC 14 e CMake 3.31, mas não foi testado. Ubuntu 22.04 traz GCC e CMake abaixo do mínimo.

## Instalar

```bash
git clone https://github.com/LZDLabs/CK.git && cd CK
scripts/install/linux.sh --all        # --dry-run mostra os pacotes sem instalar
scripts/doctor.sh --profile cpp
scripts/validate.sh --quick
```

| Opção | Acrescenta |
|---|---|
| (nenhuma) | git, curl, jq, Python, GCC, Clang, CMake, Ninja, Make |
| `--extras` | sanitizers do Clang, clang-tidy, gdb, valgrind, strace, ccache, cppcheck, shellcheck |
| `--cross-arm64` | GCC cruzado e QEMU |
| `--jdk` | OpenJDK 21 |

O Node do Ubuntu 24.04 é o 18, antigo demais. Use [nodejs.org](https://nodejs.org/en/download), `nvm` ou a imagem Docker.

## Outras distribuições

| Ubuntu | Fedora | Arch |
|---|---|---|
| `build-essential` | `gcc gcc-c++ make` | `base-devel` |
| `clang libclang-rt-dev` | `clang compiler-rt` | `clang compiler-rt` |
| `cmake ninja-build` | `cmake ninja-build` | `cmake ninja` |
| `openjdk-21-jdk-headless` | `java-21-openjdk-devel` | `jdk21-openjdk` |
| `qemu-user` | `qemu-user` | `qemu-user` |

O script não instala nessas distribuições; a tabela é um ponto de partida **não testado**.

## Variáveis

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export GEODE_SDK="$HOME/.geode/sdk"
export PATH="$HOME/.local/bin:$ANDROID_HOME/platform-tools:$PATH"
```

## Problemas comuns

- **Proxy corporativo**: `curl` e `apt` leem `https_proxy`; Gradle precisa de `-Dhttps.proxyHost` em `GRADLE_OPTS`. Nunca desligue a verificação TLS: instale o certificado da empresa.
- **Sem root**: os instaladores do Android, Geode e Godot usam pasta do usuário; só `linux.sh` precisa de `sudo`.
- **WSL2**: trabalhe em `~`, não em `/mnt/c`, que é lento e perde permissões.
