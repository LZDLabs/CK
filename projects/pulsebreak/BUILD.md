# Build do PulseBreak

```bash
npm ci
npm run typecheck && npm test
npm run dev                    # navegador
npm run build:web              # pacote web
node tools/build-play.mjs      # AAB e APK da Play Store; exige a keystore
```

O script de Play Store lê a chave de variáveis de ambiente ou da configuração local descrita em `docs/PREPARACAO-AAB.md`.

## Resultado em 21/12/2026

| Etapa | Resultado |
|---|---|
| `npm ci`, tipos, build web | Passou |
| Build da Play sem chave | Para com erro, como deve |
| Build da Play com chave **descartável** | AAB de 27,4 MB e APK de 25,7 MB em 2 min 10 s, estrutura e assinatura conferidas |

Os artefatos do teste foram feitos numa cópia e **não podem ser publicados**: a chave não é a do dono. Eles provam que o projeto compila.

## Versão nova

1. Aumente `androidVersionCode` sempre e `androidVersionName` quando fizer sentido.
2. Mudou regra do motor? Aumente a versão dele e publique o verificador antes.
3. Gere com a chave de upload do dono e confira com `build-system/verify-artifact.sh ARQUIVO --require-signed`.
4. Envie ao teste interno da Play antes da produção.
