# Fluxo de build Android

```text
doctor → versão → testes + lint → APK debug → aparelho → AAB assinado → teste interno
```

1. `scripts/doctor.sh --profile android`.
2. Identifique o tipo do projeto:

| Projeto | Comando |
|---|---|
| Gradle (template) | `build-system/android.sh PROJETO --test --lint --apk-debug` |
| Godot | `godot --headless --path PROJETO --export-debug "PRESET" saida.apk` |
| Outro | O comando que o projeto documenta |

3. Instale e teste: `adb install -r APK`.
4. Aumente `versionCode`.
5. Gere o AAB com a chave do dono em variáveis de ambiente.
6. `build-system/verify-artifact.sh app.aab --require-signed`.
7. Teste o mesmo AAB como a Play entrega, com o [bundletool](https://developer.android.com/tools/bundletool):

```bash
bundletool build-apks --bundle=app.aab --output=app.apks --connected-device
bundletool install-apks --apks=app.apks
```

8. Envie ao teste interno.

O passo a passo com erros comuns está na skill [compilar-android](../skills/compilar-android/SKILL.md).

## Pontos de parada

- Não há keystore: **pare**. Não crie outra para um app já publicado.
- Envio à Play e mudança de preço ou de produto exigem o dono.
- `targetSdk` abaixo do exigido pela Play.

O `bundletool` não foi executado na construção deste repositório.
