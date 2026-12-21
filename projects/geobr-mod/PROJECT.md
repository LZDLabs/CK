# GeoBR Mod

Mod de Geometry Dash para a comunidade brasileira, com servidor próprio (GDPS), progressão, comunidade e um modo de jogo original, o **Arrow**.

| Item | Valor |
|---|---|
| Mods | `geobr.geobrmod` (principal) e `geobr.gdps` (troca de servidor, com saves separados) |
| Linguagem | C++23 sobre o Geode |
| Backend | Supabase |
| Plataformas | Android ARM64 e Windows; os ajustes de interface são feitos para Android |
| Código | `LZDLabs/GeoBrGDPS` (privado) |
| Distribuição | `LZDLabs/GeoBR-updates-` (pacotes e `latest.json`) e `LZDLabs/Mods.geode` (catálogo) |

## Funcionalidades presentes no código

- Modo Arrow, com física própria, portal, skins e integração com o editor.
- Edição colaborativa de fases em salas, com chat e junção automática das edições.
- Progressão: missões, passe, caixas, loja e rankings.
- Comunidade: perfis, grupos, chat e mensagens, com moderação no servidor.
- Evento de Natal e campanha de fases.
- Atualização automática com conferência de SHA-256.

## Linhas de versão

| Geometry Dash | Branch | Versão na branch | Geode |
|---|---|---|---|
| 2.2081 | `main` | 1.17.0 | 5.9.0 |
| 2.2091 | `gd2209-natal` | 1.17.2 | 6.0.0 |
| teste | `geobr-1.18` | 1.18.0 | confira o `mod.json` |

**Atenção:** o publicado para 2.2091 é mais novo do que qualquer branch. Leia os [problemas conhecidos](KNOWN_ISSUES.md) antes de mexer.
