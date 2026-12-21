# Projetos

Memória técnica de cada projeto, conferida no código em **21/12/2026**. O código fica nos repositórios próprios; se houver diferença, o código vence.

| Projeto | O que é | Stack | Código |
|---|---|---|---|
| [GeoBR Mod](geobr-mod/PROJECT.md) | Mod e servidor de Geometry Dash | C++23, Geode, Supabase | Privado |
| [PulseBreak](pulsebreak/PROJECT.md) | Jogo de ritmo para Android | TypeScript, Preact, Canvas, Java, Supabase | Privado |
| [Knockout](knockout/PROJECT.md) | Torneio 3D multiplayer | Godot 4.4, GDScript, Supabase | Privado |
| [Togi Bot](togi-bot/PROJECT.md) | Bot de WhatsApp | Node.js, Baileys, SQLite | Público, licença proprietária |
| [LZ Labs](lz-labs/PROJECT.md) | Portal de projetos | Next.js, React, Tailwind | Público |

Cada pasta tem os mesmos nove documentos: `PROJECT`, `ARCHITECTURE`, `ENVIRONMENT`, `DEPENDENCIES`, `BUILD`, `TESTING`, `KNOWN_ISSUES`, `CHANGELOG` e `NEXT_STEPS`.

## Este repositório é público

Três projetos são privados. Por isso, aqui entram só tecnologia, arquitetura geral, comandos e situação. **Não** entram código-fonte, endereços e identificadores de backend, dados de jogadores, contas, formas de acesso administrativo nem vulnerabilidades. Esses assuntos ficam nos repositórios privados; os documentos daqui dizem em qual arquivo procurar.

Para anotações privadas locais, use a pasta `/private/` na raiz, que o Git ignora. Se o dono quiser reunir tudo num lugar só, o caminho é tornar este repositório privado.

## Regras de atualização

- Toda afirmação de situação leva data e origem: quem rodou, com que comando.
- Use as etiquetas de [STATUS](../docs/STATUS.md): implementado, documentado, testado, não testado, pendente.
- Ao terminar um trabalho, atualize `CHANGELOG`, `KNOWN_ISSUES` e `NEXT_STEPS`.
- O roteiro para assumir um projeto é a skill [continuar-projeto](../skills/continuar-projeto/SKILL.md).
