# Knockout

Jogo de festa em 3D com torneios de até 40 jogadores, para Android. Vagas vazias são ocupadas por bots, sempre identificados.

| Item | Valor |
|---|---|
| Pacote | `com.lzapps.knockout`, versão 0.1.0 |
| Motor | Godot 4.4.1, GDScript |
| Rede | ENet (UDP), servidor dedicado autoritativo |
| Backend | Supabase: contas, economia e ranking |
| Código | `LZDLabs/Knockout-` (privado), branch `claude/loving-hamilton-ybe5vt` |

## Funcionalidades presentes no código

- 16 mapas de corrida, eliminação e simulação.
- Torneio em quatro rodadas: 40 → 20 → 10 → 5 → 1.
- Partida rápida, treino, sala por IP e modo ranqueado.
- Bots, queda por impacto, personagens de pelúcia, acessórios e emotes.
- Contas, loja, caixas gratuitas com chances visíveis, passe, missões e denúncias.
- Painel administrativo web e dentro do jogo.

## Situação em 21/12/2026

Joga-se **off-line contra bots**. O servidor dedicado compila e aceita conexão, mas não há servidor público no ar, compras nem anúncios premiados. A fonte de verdade é `docs/estado.md`, no repositório privado, que separa o que foi testado do que não foi.
