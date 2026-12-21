---
name: compilar-arm64
description: Faz cross-compile de C/C++ para Linux ARM64 a partir de x86_64 e testa com QEMU. Use para gerar binários aarch64 ou investigar falhas que só ocorrem em ARM.
---

# Compilar para ARM64

1. Instale: `scripts/install/linux.sh --cross-arm64`.
2. Rode: `build-system/cpp.sh PROJETO --arch arm64`. Os testes passam por `qemu-aarch64` automaticamente.
3. Confira a arquitetura: `build-system/verify-artifact.sh BINÁRIO` deve dizer `AArch64`.

## Atenção

- **Linux ARM64 não é Android ARM64.** Android usa Bionic e o NDK; veja [compilar-android](../compilar-android/SKILL.md) e [compilar-geode](../compilar-geode/SKILL.md).
- Biblioteca de terceiros precisa existir também para ARM64. Se o CMake achar a de x86, a busca do toolchain está errada; compare com [aarch64-linux-gnu.cmake](../../build-system/cmake/aarch64-linux-gnu.cmake).
- `char` é sem sinal em ARM e o modelo de memória é mais fraco: corridas escondidas em x86 aparecem aqui. Rode ThreadSanitizer.
- QEMU valida a lógica, não o desempenho.

## Pronto quando

Os testes passaram sob QEMU e o artefato foi identificado como AArch64. Registre "emulado", não "testado em ARM".
