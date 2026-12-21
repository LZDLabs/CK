# Docker

| Imagem | Conteúdo | Tamanho aproximado |
|---|---|---|
| `lz-dev:base` | Ubuntu 24.04, GCC, Clang, CMake, ARM64 cruzado + QEMU, Node 22, JDK 21, ferramentas de análise | 2,6 GB |
| `lz-dev:full` | base + Android SDK, NDK e Geode | 7,3 GB |
| `lz-dev:alpine` | Alpine com Node 22 e C/C++ (musl) | menos de 1 GB |

```bash
docker build -f environment/docker/Dockerfile --target base -t lz-dev:base .
docker build -f environment/docker/Dockerfile --target full -t lz-dev:full .
```

O contexto é a **raiz** do repositório, porque a imagem usa os mesmos instaladores.

## Rodar isolado

```bash
environment/docker/run.sh --no-network . -- build-system/cpp.sh templates/cpp-cmake --sanitize address --out /tmp/b
environment/docker/run.sh --image lz-dev:full PROJETO -- bash
```

O [run.sh](run.sh) monta só a pasta indicada, remove privilégios do kernel, limita processos e memória e roda com o seu usuário. Use `--no-network` com código em que você não confia.

**Limites do isolamento:** a pasta montada pode ser alterada, e o kernel é compartilhado com o host. Para malware, use uma máquina virtual. Não monte `/var/run/docker.sock`, `~/.ssh` nem a pasta pessoal.

O primeiro build de um mod Geode baixa dependências e por isso precisa de rede.

## Problemas comuns

- **Proxy com certificado próprio**: `apt` e `curl` falham com erro de TLS. Crie uma imagem-base com o certificado e use `--build-context ubuntu:24.04=docker-image://SUA_BASE`.
- **Arquivos do root na pasta**: acontece com `docker run` direto; o `run.sh` evita.
- **Sem espaço**: `docker system df` mostra o uso. Confira antes de rodar `docker system prune`.

Situação de cada imagem em [STATUS](../../docs/STATUS.md). Referência: [Dockerfile](https://docs.docker.com/reference/dockerfile/).
