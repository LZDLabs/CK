# Testes do Knockout

## Executado em 21/12/2026

| Verificação | Resultado |
|---|---|
| `--test=compile` | 0 falhas |
| `--test=toy_city` com bots | Encerrou por **tempo limite** de 60 s, sem erro de script; a rodada completa não foi confirmada |
| Servidor + cliente `--test=join` | Conectou e recebeu eventos do lobby; nada além do lobby foi observado |
| Aparelho Android | **Não testado** |

A documentação do projeto relata torneio completo de 40 com bots e partida contra o servidor. Esses resultados são do projeto e não foram reproduzidos aqui.

## Como rodar

```bash
godot --headless --path game --import
godot --headless --path game -- --test=compile
godot --headless --path game -- --test=NOME_DO_MAPA
```

## O que falta cobrir

1. Cada um dos 16 mapas até o fim, com tempo suficiente.
2. Rede com atraso e perda: `sudo tc qdisc add dev lo root netem delay 80ms 20ms loss 2%` (desfaça com `tc qdisc del dev lo root`).
3. Cliente malicioso: posição impossível, RPC de outro jogador, excesso de mensagens.
4. Quarenta conexões reais: CPU e banda do servidor.
5. Aparelho simples: FPS por mapa, temperatura e controles.
