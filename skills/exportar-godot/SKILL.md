---
name: exportar-godot
description: Importa, testa, exporta e executa projetos Godot 4 em modo headless, inclusive servidor dedicado e APK. Use em tarefas do Knockout ou de jogos Godot.
---

# Exportar projeto Godot

1. `scripts/install/godot.sh --templates` na **mesma** versão do projeto (`config/features` em `project.godot`).
2. Importe: `godot --headless --path PROJETO --import`. Na primeira vez saem erros de recurso ainda não importado; rode de novo e só então avalie.
3. Teste. No template: `godot --headless --path PROJETO --script res://tests/run_tests.gd`.
4. Exporte: `godot --headless --path PROJETO --export-debug "NOME DO PRESET" saida.apk`.
5. Valide com `build-system/verify-artifact.sh`.

Para APK, o editor precisa de `export/android/android_sdk_path`, `java_sdk_path` e do keystore de debug em `~/.config/godot/editor_settings-4*.tres`.

## Atenção

- **Código de saída 0 não basta**: o Godot pode sair com 0 depois de erro de script. Procure `SCRIPT ERROR` no log e confirme que o arquivo existe.
- Cliente e servidor precisam sair do mesmo commit.
- Exportação de release exige a chave do dono.

## Pronto quando

Import limpo, testes sem falha, artefato validado e, se há rede, um cliente entrou no servidor. Diga até onde a partida foi observada.
