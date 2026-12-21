# Skills

Procedimentos curtos, um por tarefa. Cada `SKILL.md` tem um cabeçalho com `name` e `description` (o formato de *Agent Skills*) e é Markdown comum: um agente sem suporte a skills só precisa ler o arquivo.

**Como usar:** compare a tarefa com a descrição, abra **uma** skill, siga os passos e confira "Pronto quando". Teoria fica em [knowledge](../knowledge/README.md).

| Skill | Quando usar |
|---|---|
| [compilar-cpp](compilar-cpp/SKILL.md) | Ao criar ou corrigir builds nativos. |
| [compilar-arm64](compilar-arm64/SKILL.md) | Para gerar binários aarch64 ou investigar falhas que só ocorrem em ARM. |
| [compilar-android](compilar-android/SKILL.md) | Em qualquer tarefa de build ou publicação Android. |
| [compilar-geode](compilar-geode/SKILL.md) | Ao mexer no GeoBR ou criar mods. |
| [exportar-godot](exportar-godot/SKILL.md) | Em tarefas do Knockout ou de jogos Godot. |
| [migrar-supabase](migrar-supabase/SKILL.md) | Para qualquer mudança de backend Supabase. |
| [debug-sistematico](debug-sistematico/SKILL.md) | Sempre que algo falha e a causa não é evidente. |
| [revisar-codigo](revisar-codigo/SKILL.md) | Antes de integrar qualquer mudança. |
| [escrever-testes](escrever-testes/SKILL.md) | Ao implementar funcionalidade, corrigir bug ou avaliar cobertura. |
| [publicar-versao](publicar-versao/SKILL.md) | Antes de lançar app, mod, site ou servidor. |
| [auditar-seguranca](auditar-seguranca/SKILL.md) | Antes de publicar e ao mexer em login, dinheiro ou dados. |
| [medir-performance](medir-performance/SKILL.md) | Quando algo está lento, consome memória demais ou perde quadros. |
| [criar-projeto](criar-projeto/SKILL.md) | Ao começar app, mod, API, site ou jogo. |
| [continuar-projeto](continuar-projeto/SKILL.md) | Ao assumir ou devolver trabalho. |

## Regras para todas

1. Só declare sucesso com o comando executado e o resultado visto.
2. Ação externa ou irreversível (publicar, migrar produção, apagar) pede autorização do dono.
3. Nenhum segredo em arquivo, log ou resposta.

## Criar uma skill

Crie `skills/NOME/SKILL.md`, com `name` igual à pasta e descrição de 40 a 1024 caracteres que diga **o que faz e quando usar**. Acrescente a linha na tabela e rode `python3 tests/check_docs.py`.
