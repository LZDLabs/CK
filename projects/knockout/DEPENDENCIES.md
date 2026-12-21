# Dependências do Knockout

| Dependência | Versão | Observação |
|---|---|---|
| Godot | 4.4.1 | Subir para outra versão pode reimportar tudo e mudar a física |
| Supabase | gerenciado | Migrações numeradas de 0001 a 0009 |
| Edge Functions | Deno | `auth` e `game-server` |
| Chave de assinatura | do dono | Fora do repositório |

O jogo não usa SDK de terceiros para anúncios ou compras até esta data. Quando entrarem, será preciso ativar o build com Gradle no preset e escolher plugins compatíveis com o Godot 4.4.

Arte, áudio e ícones são gerados por scripts do próprio projeto em `tools/`, segundo a documentação. Ao incluir recurso externo, registre a licença.

Referências: [Godot 4.4.1](https://godotengine.org/download/archive/4.4.1-stable/), [exportar para Android](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html).
