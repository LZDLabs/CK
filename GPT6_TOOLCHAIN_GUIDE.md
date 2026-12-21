# GPT-6: guia de toolchains

Caminho mais curto do pedido ao artefato. Versões em [versions.env](toolchains/versions.env); explicações em [toolchains](toolchains/README.md).

## Instalar pelo que você vai fazer

| Tarefa | Comandos | Conferir |
|---|---|---|
| C/C++ e ARM64 | `scripts/install/linux.sh --all` | `doctor.sh --profile cpp` |
| Web, backend, LZ Labs | Node 22 | `doctor.sh --profile node` |
| Togi Bot | Node 24 | `node -v` |
| Android, PulseBreak | `linux.sh --jdk`, `android-sdk.sh` | `doctor.sh --profile android` |
| Geode, GeoBR | anterior + `android-sdk.sh --ndk`, `geode.sh` | `doctor.sh --profile geode` |
| Knockout | `godot.sh --templates` | `doctor.sh --profile godot` |

## Compilar

| Artefato | Comando |
|---|---|
| Biblioteca ou programa | `build-system/cpp.sh P [--lib shared] [--arch arm64]` |
| APK e AAB | `build-system/android.sh P --apk --aab` |
| `.geode` | `build-system/geode.sh P [--dep X.geode]` |
| Site | `npm ci && npm run build` |
| Pacote reproduzível | `build-system/package.sh PASTA nome-1.0.0` |

Projetos com processo próprio: leia `projects/NOME/BUILD.md`.

## Rede necessária

| Domínios | Para |
|---|---|
| `archive.ubuntu.com`, `security.ubuntu.com` | Pacotes do sistema |
| `github.com`, `api.github.com`, `release-assets.githubusercontent.com`, `codeload.github.com` | Código, Geode, Godot, CPM |
| `dl.google.com`, `maven.google.com` | SDK, NDK, bibliotecas Android |
| `repo.maven.apache.org`, `repo1.maven.org`, `plugins.gradle.org`, `services.gradle.org` | Gradle |
| `registry.npmjs.org` | npm |
| `registry-1.docker.io`, `auth.docker.io` | Imagens |

Instale com rede e, depois, trabalhe com a rede fechada se o código não for confiável. O primeiro build do Geode baixa dependências; os seguintes usam cache.

## Armadilhas já pagas

1. NDK r28 não compila Geode 6: use r29.
2. GeoBR com Geode 6.0.0: `-DFMT_MODULE=OFF`.
3. Alpine não roda NDK nem Godot oficiais.
4. Godot sai com 0 mesmo com erro: leia o log.
5. APK assinado com chave descartável não se publica.
6. Contêiner em nuvem costuma não ter `/dev/kvm`: sem emulador Android.
7. Não apague a pasta de SDK para "limpar": são gigabytes para baixar de novo.

## Quando uma ferramenta falha

Leia o **primeiro** erro, rode o doctor e consulte [problemas comuns](docs/TROUBLESHOOTING.md). Não troque versão ao acaso: a combinação registrada é a que foi testada.
