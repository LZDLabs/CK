# Templates

Projetos mínimos que compilam e têm testes. Copie, renomeie e apague o que não usar, seguindo a skill [criar-projeto](../skills/criar-projeto/SKILL.md).

| Template | Conteúdo | Verificar |
|---|---|---|
| [cpp-cmake](cpp-cmake/CMakeLists.txt) | Biblioteca, programa, testes e pacote CMake instalável | `build-system/cpp.sh templates/cpp-cmake` |
| [cpp-geode-mod](cpp-geode-mod/mod.json) | Mod com botão no menu e configuração | `build-system/geode.sh templates/cpp-geode-mod` |
| [android-kotlin](android-kotlin/app/build.gradle.kts) | App Kotlin sem bibliotecas de terceiros, com teste de unidade e R8 | `build-system/android.sh templates/android-kotlin` |
| [backend-node](backend-node/src/app.js) | API HTTP com SQLite embutido, sem dependências | `cd templates/backend-node && node --test` |
| [web](web/package.json) | TypeScript, Vite e Vitest | `npm ci && npm test && npm run build` |
| [supabase](supabase/migrations/20260101000000_init.sql) | RLS, função idempotente, Edge Function e teste de ataque | `templates/supabase/tests/run.sh` |
| [game-godot](game-godot/project.godot) | Regras de partida separadas da cena, com testes headless | `godot --headless --path templates/game-godot --script res://tests/run_tests.gd` |

## Decisões

- **Poucas dependências.** O backend usa `node:sqlite` e `node:http`; troque quando precisar, não antes.
- **Regra separada da plataforma**, para testar sem aparelho, engine ou jogo.
- **Versões fixas**: lockfile no web, wrapper do Gradle com hash, imagem de PostgreSQL por versão.
- **Sem licença de uso definida.** O dono do repositório ainda não escolheu uma; combine antes de redistribuir.

As Edge Functions do template não foram executadas em um Supabase real: só a SQL foi testada, contra PostgreSQL 17.
