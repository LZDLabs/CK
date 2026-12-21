# Alpine

Distribuição pequena com **musl** no lugar da glibc e BusyBox no lugar das ferramentas GNU. Boa para serviços em contêiner e binários estáticos de C/C++.

```bash
docker build -f environment/docker/Dockerfile.alpine -t lz-dev:alpine .
environment/docker/run.sh --image lz-dev:alpine --no-network . -- \
  build-system/cpp.sh templates/cpp-cmake --out /tmp/build
```

Binário totalmente estático, que roda em qualquer Linux da mesma arquitetura:

```bash
build-system/cpp.sh templates/cpp-cmake --out /tmp/b -- -DCMAKE_EXE_LINKER_FLAGS=-static
```

## Diferenças que causam erro

| Assunto | Efeito |
|---|---|
| Binários glibc | `not found` ao executar, embora o arquivo exista |
| Módulos npm nativos | Precisam de versão `linuxmusl`, ou compilam do zero |
| Pacotes Python | Precisam de *wheel* `musllinux` |
| Pilha de thread | 128 KiB por padrão, contra 8 MiB na glibc: recursão profunda cai |
| Shell | `sh` é o do BusyBox; os scripts daqui instalam e exigem Bash |

## Não use para

Android SDK/NDK, Geode, Godot oficial e ThreadSanitizer ou AddressSanitizer do GCC, que o Alpine não empacota de forma completa.

## Situação

O job `docker` da [CI](../../.github/workflows/ci.yml) constrói a imagem e compila o template C++ dentro dela, sem rede: aprovado em 21/12/2026. O binário totalmente estático do exemplo acima não foi testado. Veja o [STATUS](../../docs/STATUS.md).

Referências: [Alpine](https://docs.alpinelinux.org/), [diferenças da musl](https://wiki.musl-libc.org/functional-differences-from-glibc.html).
