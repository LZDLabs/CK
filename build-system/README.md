# Sistema de build

Scripts finos sobre as ferramentas padrão. Todos aceitam `--help`, falham com código diferente de 0 e **verificam o artefato** antes de dizer que deu certo.

| Script | Produz |
|---|---|
| [cpp.sh](cpp.sh) | Executáveis e bibliotecas C/C++, x86_64 ou ARM64, com testes |
| [android.sh](android.sh) | APK e AAB, com testes e lint |
| [geode.sh](geode.sh) | Pacote `.geode` para Android ARM64 |
| [verify-artifact.sh](verify-artifact.sh) | Verificação de estrutura, arquitetura, assinatura e SHA-256 |
| [package.sh](package.sh) | `.tar.gz` reproduzível e `SHA256SUMS` |

## Matriz

| Alvo | Comando | Situação |
|---|---|---|
| Linux x86_64, estática | `cpp.sh P` | Testado |
| Linux x86_64, compartilhada | `cpp.sh P --lib shared` | Testado |
| Clang + ASan/UBSan, TSan | `cpp.sh P --compiler clang --sanitize address` ou `thread` | Testado |
| Linux ARM64 | `cpp.sh P --arch arm64` | Testado com QEMU |
| APK debug, release e AAB | `android.sh P --apk-debug --apk --aab` | Compilado; não executado em aparelho |
| Geode Android64 | `geode.sh P` | Compilado; não executado no jogo |
| Windows (MSVC) | CMake direto | Testado na CI |
| Android nativo via CMake | `-DCMAKE_TOOLCHAIN_FILE=$NDK/build/cmake/android.toolchain.cmake -DANDROID_ABI=arm64-v8a` | Documentado |

## Exemplos

```bash
build-system/cpp.sh templates/cpp-cmake --compiler clang --sanitize thread
build-system/android.sh templates/android-kotlin --test --lint --apk-debug --aab
build-system/geode.sh MOD --dep companheiro.geode --out build/gd2209 -- -DFMT_MODULE=OFF
build-system/verify-artifact.sh app.aab --require-signed
SOURCE_DATE_EPOCH="$(git log -1 --format=%ct)" build-system/package.sh pasta nome-1.0.0
```

## O que a verificação garante

Estrutura, presença dos arquivos essenciais, arquitetura do ELF, assinatura quando exigida e hash. **Não garante** que o programa funciona: isso é papel dos testes e, em celular e mod, do aparelho.

Os scripts procuram a toolchain no ambiente e nos caminhos comuns. Se algo faltar, eles dizem qual instalador usar; `scripts/doctor.sh` mostra o quadro inteiro.
