# Ambiente completo x86_64: C/C++, ARM64 cruzado, Node, JDK, Android SDK/NDK e Geode.
# Construa da RAIZ do repositório:
#   docker build -f environment/docker/Dockerfile --target base -t lz-dev:base .
#   docker build -f environment/docker/Dockerfile --target full -t lz-dev:full .   (~7 GB)
FROM ubuntu:24.04 AS base
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
COPY toolchains /opt/lz/toolchains
COPY scripts /opt/lz/scripts
RUN /opt/lz/scripts/install/linux.sh --all && rm -rf /var/lib/apt/lists/*
# Node oficial, copiado da imagem oficial: o do Ubuntu 24.04 é antigo demais (18).
COPY --from=node:22-bookworm-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=node:22-bookworm-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
# A imagem oficial já traz o usuário `ubuntu` (UID 1000).
WORKDIR /work
USER ubuntu

FROM base AS full
USER root
ENV ANDROID_HOME=/opt/android-sdk GEODE_SDK=/opt/geode/sdk
# O sdkmanager extrai os executáveis só para o dono; run.sh roda com o UID de quem chama.
RUN /opt/lz/scripts/install/android-sdk.sh --dir "$ANDROID_HOME" --ndk \
 && /opt/lz/scripts/install/geode.sh --dir "$GEODE_SDK" --bin-dir /usr/local/bin \
 && git config --system --add safe.directory "$GEODE_SDK" \
 && chmod -R go=u,go-w "$ANDROID_HOME" "$GEODE_SDK"
USER ubuntu
