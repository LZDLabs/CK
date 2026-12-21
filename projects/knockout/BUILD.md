# Build do Knockout

```bash
./tools/build.sh debug     # APK de teste
./tools/build.sh server    # servidor Linux
./tools/build.sh release   # exige a keystore do dono em variáveis de ambiente
```

Release usa `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` e `_PASSWORD`.

## Resultado em 21/12/2026

| Etapa | Resultado |
|---|---|
| Importar o projeto | Saiu com 0; 28 linhas de erro na primeira importação, ligadas à fonte ainda não importada |
| APK debug | 79,8 MB, assinatura de debug conferida |
| Servidor Linux | 85,7 MB; iniciou e aceitou um cliente |
| Release e AAB | Não gerados: faltam a chave e o preset |

## Para a Play Store

1. Ative `gradle_build/use_gradle_build` e exporte AAB.
2. Ajuste o `targetSdk`: o APK de debug saiu com **34**. Confira o [requisito atual da Play](https://developer.android.com/google/play/requirements/target-sdk).
3. Assine com a chave de upload do dono.
4. Gere app e servidor do **mesmo commit**.

O Godot pode sair com código 0 mesmo após erro: confira o log e o arquivo, como na skill [exportar-godot](../../skills/exportar-godot/SKILL.md).
