# PulseBreak

Jogo de ritmo e precisão, em tela horizontal, para Android. O jogador move uma bolinha e aciona áreas no tempo da música.

| Item | Valor |
|---|---|
| Pacote | `com.lzapps.pulsebreak` |
| Versão no código | `package.json` 1.0.0; Android 1.0.0.2, código 10105 |
| Stack | TypeScript, Preact, Canvas, esbuild; camada Android em **Java** com WebView |
| Backend | Supabase: PostgreSQL com RLS, Edge Functions e Storage |
| Serviços | AdMob, consentimento (UMP) e Google Play Billing |
| Código | `LZDLabs/PulseBreak-cod-Fonte` (privado), branch `pulsebreak-1.0.1` |
| Idiomas | Inglês e português |

> O pedido original citava Kotlin. O código Android do projeto é **Java**; não há Kotlin.

## Funcionalidades presentes no código

- 16 fases oficiais em quatro seções, modo normal e treino com checkpoints.
- Editor de fases em celular, com publicação verificada pelo servidor.
- Comunidade: busca, avaliação, comentários, perfis, rankings e eventos.
- Itens visuais, moeda do jogo, passe, loja e anúncios.
- Três esquemas de controle por toque.
- Moderação por cargos, com auditoria.

## Onde ler mais, no repositório privado

`RESUMO-PARA-GPT.md` (visão geral, com trechos de outubro), `docs/SUPABASE.md`, `docs/TESTES.md`, `docs/PREPARACAO-AAB.md`, `docs/GOOGLE-PLAY-BILLING.md` e `docs/ANUNCIOS.md`.
