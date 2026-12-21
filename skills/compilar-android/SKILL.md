---
name: compilar-android
description: Gera e valida APK e AAB com Gradle, roda testes e lint e assina o release sem expor a chave. Use em qualquer tarefa de build ou publicação Android.
---

# Compilar para Android

1. `scripts/doctor.sh --profile android`. Sem SDK: `scripts/install/android-sdk.sh`.
2. Desenvolvimento: `build-system/android.sh PROJETO --test --lint --apk-debug`.
3. Release: `build-system/android.sh PROJETO --test --lint --apk --aab`, com a chave só em variáveis:

```bash
export LZ_KEYSTORE=/fora/do/repo/upload.jks LZ_KEY_ALIAS=upload
read -rs LZ_KEYSTORE_PASSWORD; read -rs LZ_KEY_PASSWORD; export LZ_KEYSTORE_PASSWORD LZ_KEY_PASSWORD
```

4. Confira: `build-system/verify-artifact.sh app.aab --require-signed`.

## Regras

- **Nunca** crie uma chave nova para publicar um app existente: a Play recusa. Peça a chave ao dono.
- Chave descartável serve para provar que o build funciona. O artefato dela não se publica.
- Aumente `versionCode` a cada envio.
- Projeto com ferramenta própria (o PulseBreak usa `tools/build-play.mjs`) segue a dele.

## Se falhar

| Sintoma | Causa provável |
|---|---|
| `SDK location not found` | `ANDROID_HOME` ausente |
| `Unsupported class file major version` | JDK novo demais para o Gradle |
| Funciona em debug, quebra em release | R8 removeu classe; ajuste as regras *keep* |
| 403 ao baixar dependência | Rede bloqueia `dl.google.com` ou `maven.google.com` |

## Pronto quando

APK e AAB foram validados, testes e lint passaram e o relatório diz se foi instalado em aparelho.
