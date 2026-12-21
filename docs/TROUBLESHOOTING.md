# Problemas comuns

Primeiro: `scripts/doctor.sh --profile TAREFA`. Ele resolve a maioria.

## Instalação

| Mensagem | Causa | Solução |
|---|---|---|
| `falha ao baixar` | Rede, proxy ou endereço alterado | Teste com `curl -I URL`; libere o domínio |
| `hash diferente` | Arquivo corrompido ou trocado | **Não ignore.** Confira a fonte oficial antes de mudar `versions.env` |
| `é preciso root` | Sem `sudo` | Rode como root ou use Docker |
| Erro de certificado | Proxy corporativo | Instale o certificado; não use `-k` |
| `No space left on device` | SDKs e builds | `du -xh --max-depth=2 ~ \| sort -h \| tail` |

## C e C++

| Mensagem | Solução |
|---|---|
| `cannot find libclang_rt` | `scripts/install/linux.sh --extras` |
| `Exec format error` | Binário de outra arquitetura: confira com `file` |
| `not found` em arquivo que existe | Binário glibc em Alpine, ou carregador ausente |
| ThreadSanitizer: `unexpected memory mapping` | Rode com `setarch -R` ou reduza `vm.mmap_rnd_bits` |

## Android

| Mensagem | Solução |
|---|---|
| `SDK location not found` | Defina `ANDROID_HOME` |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Assinatura diferente da instalada |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | Aumente `versionCode` |
| Gradle sem rede atrás de proxy | Configure `systemProp.https.proxyHost` em `~/.gradle/gradle.properties` |

## Geode

| Mensagem | Solução |
|---|---|
| `atomic_ref` | NDK r29 |
| `No current profile found` | `EXTERNALS` no CMake e `--dep` no script |
| `dubious ownership` | `git config --global --add safe.directory CAMINHO_DO_SDK` |
| Mod não aparece no jogo | Versão do GD ou do Geode diferente do `mod.json` |

## Node

| Mensagem | Solução |
|---|---|
| npm falha com `edgesOut` | Defeito do npm com certas árvores: use a versão do pacote indicada no template |
| `ERR_UNKNOWN_FILE_EXTENSION ".ts"` | Node anterior ao 22.18 não executa TypeScript direto |
| `invalid ELF header` | `node_modules` copiado de outro sistema: `npm ci` |

## Docker

| Mensagem | Solução |
|---|---|
| `permission denied` em `docker.sock` | Entre no grupo `docker` (equivale a root) ou use `sudo` |
| Build lento em ARM | Emulação; veja [ARM64](../environment/arm64/README.md) |

Não achou? Siga a skill [debug-sistematico](../skills/debug-sistematico/SKILL.md) e acrescente a solução aqui.
