# Dependências do Togi Bot

| Pacote | Versão declarada | Uso |
|---|---|---|
| `@whiskeysockets/baileys` | 6.7.23 | WhatsApp |
| `better-sqlite3` | `file:vendor/better-sqlite3` | Adaptador próprio sobre `node:sqlite` |
| `yt-search` | 2.13.1 | Busca |
| `@hoangquyet/ytdown` | 1.0.2 | Mídia |
| `fluent-ffmpeg` | ^2.1.2 | Áudio e vídeo |
| `dotenv`, `node-webpmux`, `pino`, `sharp`, `ffmpeg-static`, `youtubei.js` | **`latest`** | Vários |

## Risco principal

Seis pacotes em `latest` e **nenhum lockfile**: cada instalação pode trazer versões diferentes, e um build que funcionava ontem pode falhar hoje sem mudança no código. Correção:

```bash
npm install                      # em Node 24, com o bot funcionando
npm ls --depth=0                 # troque cada "latest" pela versão exibida
npm install && git add package.json package-lock.json
```

Depois use `npm ci` no Dockerfile.

Outros cuidados: `fluent-ffmpeg` está arquivado pelo autor; bibliotecas de YouTube quebram com frequência e podem contrariar os termos do serviço; a versão 7 do Baileys muda identificadores, então a migração precisa de plano próprio.
