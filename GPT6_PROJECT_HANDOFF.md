# GPT-6: assumir um projeto

Roteiro para usar este ambiente em **qualquer** projeto da pessoa. Este repositório não contém projetos nem dados deles.

## O que a pessoa informa

```text
Repositório e branch: …
O que é o projeto: …
O que já funciona / o que está quebrado: …
Tarefa de agora e como saber que ficou pronta: …
O que não pode mudar: …
O que você tem: aparelho, chave de assinatura, conta de serviço
```

Senhas, tokens e keystores não vão na conversa.

## O que o agente faz

1. Declara quais ferramentas tem: arquivos, terminal, rede, escrita no Git.
2. Identifica a tecnologia e instala só o necessário: [guia de toolchains](GPT6_TOOLCHAIN_GUIDE.md).
3. Roda build e testes **antes** de mudar algo e anota as falhas antigas.
4. Aponta diferenças entre documentação e código.
5. Escolhe uma skill e trabalha em branch própria.
6. Entrega com comando, resultado e o que não foi verificado.

## Tecnologia → ponto de partida

| Projeto | Skill | Guia |
|---|---|---|
| C ou C++ | [compilar-cpp](skills/compilar-cpp/SKILL.md) | [C++](knowledge/linguagens/cpp.md) |
| App Android | [compilar-android](skills/compilar-android/SKILL.md) | [Android](knowledge/aplicacoes/android.md) |
| Mod Geode | [compilar-geode](skills/compilar-geode/SKILL.md) | [Mods](knowledge/aplicacoes/geode-mods.md) |
| Jogo Godot | [exportar-godot](skills/exportar-godot/SKILL.md) | [Jogos](knowledge/aplicacoes/jogos.md) |
| Backend Supabase | [migrar-supabase](skills/migrar-supabase/SKILL.md) | [Supabase](knowledge/aplicacoes/supabase.md) |
| Site ou API | [criar-projeto](skills/criar-projeto/SKILL.md) | [Frontend](knowledge/web/frontend.md), [Backend](knowledge/web/backend.md) |

Projeto parado ou sem documentação: [fluxo de recuperação](workflows/recuperacao.md). Nota de passagem para o próximo agente: [continuar-projeto](skills/continuar-projeto/SKILL.md).
