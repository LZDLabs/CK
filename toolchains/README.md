# Toolchains

[versions.env](versions.env) é a **fonte única** das versões que os scripts, o Dockerfile e a CI usam. Esta página explica o porquê e o que foi verificado.

| Ferramenta | Mínimo exigido | Usado na validação (dez/2026) | Papel | Fonte oficial |
|---|---|---|---|---|
| GCC | 13 | 13.3.0 | C++20, compilador padrão em Linux | [gcc.gnu.org](https://gcc.gnu.org/) |
| Clang | 17 | 18.1.3 | Sanitizers, `clang-tidy`, segundo compilador | [clang.llvm.org](https://clang.llvm.org/) |
| CMake | 3.25 | 3.28.3 | Gera o build | [cmake.org](https://cmake.org/documentation/) |
| Ninja | 1.10 | 1.11.1 | Executa o build | [ninja-build.org](https://ninja-build.org/) |
| Make | n/a | 4.3 | Projetos legados | [gnu.org](https://www.gnu.org/software/make/) |
| Node.js / npm | 22 | 22.23.5 / 10.9.9 | Web, backend, PulseBreak | [nodejs.org](https://nodejs.org/) |
| Python / pip | 3.11 | 3.13.18 | Testes e automação | [python.org](https://www.python.org/) |
| JDK | 17 | 21 | Gradle e Android | [adoptium.net](https://adoptium.net/) |
| Gradle | wrapper | 8.14.3 | Build Android | [gradle.org](https://gradle.org/) |
| Android Gradle Plugin | por projeto | 8.13.0 | Build Android | [Notas do AGP](https://developer.android.com/build/releases/gradle-plugin) |
| Android SDK | API 36 | build-tools 36.0.0 | APK e AAB | [Android Studio](https://developer.android.com/studio) |
| Android NDK | r29 | 29.0.14206865 | Código nativo e Geode | [NDK](https://developer.android.com/ndk/downloads) |
| Geode SDK / CLI | por mod | 6.1.0 e 6.0.0 / 4.0.2 | Mods | [docs.geode-sdk.org](https://docs.geode-sdk.org/) |
| Godot | igual ao projeto | 4.4.1 | Knockout | [godotengine.org](https://godotengine.org/) |
| Git | 2.34 | 2.43.0 | Versionamento | [git-scm.com](https://git-scm.com/) |

## Compatibilidade que já causou erro

| Combinação | Resultado | O que fazer |
|---|---|---|
| Geode 6 + NDK r28 | Não compila: a libc++ não tem `std::atomic_ref` | NDK r29. O GeoBR também tem um *shim* para o r28 |
| `ANDROID_NDK_HOME` do sistema com NDK antigo | `Clang version is too old` no Geode, visto no GitHub Actions | Os scripts usam a versão fixada; `LZ_NDK_HOME` força outra |
| GeoBR com Geode 6.0.0 + NDK r29 | Falha em módulos do `fmt` | `-DFMT_MODULE=OFF` |
| Clang sem `libclang-rt-dev` | Sanitizer não liga | `scripts/install/linux.sh --extras` |
| npm 10.9 + vitest 4.1.12 | npm aborta com `edgesOut` | vitest 5.1.2, usado no template |
| Node 22 + Togi Bot | Instala, mas o projeto declara Node ≥ 24 | Use Node 24 para esse projeto |
| NDK, build-tools ou Godot oficiais em Alpine | Não executam: são glibc | [Imagem Ubuntu](../environment/docker/README.md) |
| NDK ou build-tools em host Linux ARM64 | O Google só publica x86_64 | Host x86_64 ou CI |
| Loader do Geode ≠ versão do jogo | Crash ou recusa na carga | Fixe `gd` e `geode` no `mod.json` |

## Escolher o compilador

- **GCC** para a entrega em Linux; **Clang** para análise e uma segunda opinião. Rodar os dois encontra avisos diferentes.
- **Clang do NDK** é obrigatório para Android. O do sistema não tem os cabeçalhos do Bionic.
- **MSVC ou clang-cl** para mods de Windows. O GeoBR tem um script próprio com clang-cl e xwin em Linux.

## Atualizar uma versão

1. Leia as notas de versão e mude só `versions.env`, incluindo o hash conferido na fonte oficial.
2. Rode o instalador em pasta nova (`--dir`) e o build do template.
3. Rode `scripts/validate.sh`, atualize esta tabela e o [STATUS](../docs/STATUS.md).

Downloads com hash fixado são recusados quando não conferem. O comando `geode.sh --version` com outra versão **não** tem hash fixado; confira a origem.
