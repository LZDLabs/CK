# Arquitetura do Knockout

```text
App Android (Godot) ──ENet/UDP──► Servidor dedicado (mesmo projeto, --server)
   │ HTTPS                            │ HTTPS + chave de servidor
   ▼                                  ▼
Supabase: Edge Function `auth`     Edge Function `game-server`
   └──────── PostgreSQL com RLS ───────┘
```

| Pasta | Conteúdo |
|---|---|
| `game/` | Jogo, menus, mapas, bots e servidor |
| `supabase/` | Migrações e Edge Functions |
| `server/` | Dockerfile e compose |
| `admin/` | Painel estático |
| `tools/` | `build.sh` e geração de arte |

## Decisões a preservar

| Decisão | Motivo |
|---|---|
| Cliente e servidor no mesmo projeto | A regra não diverge |
| Servidor simula física, eliminação e bots | O cliente não decide resultado |
| Só servidor com chave registrada gera recompensa | Partida off-line ou sala particular não fabrica moeda |
| O banco guarda só o hash da chave do servidor | Vazamento do banco não entrega a chave |
| Bots sempre marcados | Transparência com o jogador |
| Cenografia parada junta por material ao carregar | Reduz chamadas de desenho sem mudar o visual |
| Renderização em modo de compatibilidade no celular | Alcança mais aparelhos |

Mapa novo segue a base comum dos existentes, para herdar largada, classificação e bots.
