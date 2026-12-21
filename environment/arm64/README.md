# ARM64 (aarch64)

## A partir de x86_64

```bash
scripts/install/linux.sh --cross-arm64
build-system/cpp.sh templates/cpp-cmake --arch arm64
```

O [toolchain CMake](../../build-system/cmake/aarch64-linux-gnu.cmake) define o compilador cruzado e `qemu-aarch64` como emulador, então `ctest` funciona sem hardware ARM. Ele gera binários para **Linux glibc**, não para Android.

## Em máquina ARM64 nativa

| Tarefa | Funciona? |
|---|---|
| C/C++, Node, Python, Java | Sim, com pacotes nativos |
| Android SDK, NDK, Geode em Linux | Não: o Google só publica x86_64 para Linux |
| macOS Apple Silicon | O SDK do Android tem versão nativa para Mac |
| Godot | Há editor Linux arm64 oficial |

Nada disso foi testado em hardware real; o doctor avisa quando detecta a arquitetura.

## Imagens Docker de várias arquiteturas

```bash
docker buildx build --platform linux/amd64,linux/arm64 -t IMAGEM --push .
```

A emulação deixa o build várias vezes mais lento. Prefira um runner ARM (`ubuntu-24.04-arm` no GitHub).

## Cuidados no código

- Modelo de memória fraco: corridas que nunca aparecem em x86 aparecem aqui.
- `char` é sem sinal: use `signed char` ou `int8_t` quando o sinal importa.
- Página de memória pode ser de 4, 16 ou 64 KiB: consulte `sysconf(_SC_PAGESIZE)`.
- Substitua intrínsecos SSE por NEON, ou use uma alternativa portável.

Referência: [Arm Learning Paths](https://learn.arm.com/).
