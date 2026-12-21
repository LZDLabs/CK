# Dependências do GeoBR Mod

| Dependência | `main` (GD 2.2081) | `gd2209-natal` (GD 2.2091) |
|---|---|---|
| Geode | 5.9.0 | 6.0.0 |
| `geobr.gdps` | ≥ 1.0.3 | ≥ 1.0.3 |
| `hjfod.gmd-api` | 1.5.0 | não usa |
| `hiimjustin000.more_icons` | ≥ 2.1.0 | não usa |
| Bindings | fixados por commit no README | os do SDK 6 |

## Cuidados

- Mod usado na ligação **precisa** estar em `dependencies` no `mod.json`. O `geobr.gdps` 1.0.0 não carregava no Android por causa disso; `tests/elf_needed.py` existe para impedir a volta.
- A linha 2.2091 retirou as dependências de terceiros. Antes de trazê-las de volta, confirme que há versão para o Geode 6.
- `matjson` 3: `matjson::Value()` é objeto vazio. Para nulo, use `matjson::Value(nullptr)`.
- Fora do jogo: Supabase, repositório de atualizações no GitHub e workflow de aviso no Discord.

Fontes: [Geode](https://github.com/geode-sdk/geode), [bindings](https://github.com/geode-sdk/bindings), [GMD API](https://github.com/HJfod/GMD-API).
