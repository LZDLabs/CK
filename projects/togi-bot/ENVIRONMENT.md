# Ambiente do Togi Bot

- **Node.js 24 ou superior** e npm.
- `ffmpeg`, que o pacote `ffmpeg-static` já traz.
- Python 3 só para a separação vocal opcional (`scripts/setup-audio-ai.sh`).
- Disco persistente para `DATABASE_PATH` e `AUTH_DIR`.

## Variáveis (sem valores)

| Variável | Uso |
|---|---|
| `PAIRING_PHONE`, `OWNER_NUMBERS` | Número do bot e donos; são dados pessoais |
| `DATABASE_PATH`, `AUTH_DIR`, `LOG_LEVEL` | Armazenamento e registro |
| `SUPABASE_URL`, `SUPABASE_SECRET_KEY` | Persistência opcional; a segunda é segredo |
| `MISTRAL_API_KEY`, `MISTRAL_MODEL` | IA |
| `JAMENDO_CLIENT_ID`, `YOUTUBE_API_KEY`, `MUSIC_MAX_BYTES` | Música |
| `TOGI_GAMES_URL`, `TOGI_GAMES_NAME` | Catálogo de jogos |

Copie `.env.example` do projeto para `.env`. Use um **número de teste** no desenvolvimento, nunca o do dono.

A hospedagem está descrita em `docs/NORTHFLANK.md`: volume montado em `/app/data` e uma réplica.
