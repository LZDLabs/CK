---
name: migrar-supabase
description: Cria e testa migrações, políticas RLS, funções SQL e Edge Functions do Supabase sem expor dados. Use para qualquer mudança de backend Supabase.
---

# Migrar o Supabase com segurança

1. Leia as migrações existentes. **Nunca** edite uma já aplicada; crie a próxima.
2. Escreva a mudança: tabela com RLS ligada, `revoke` amplo e `grant` mínimo, função com `search_path = ''`.
3. Escreva um teste que **tenta violar** a regra, no modelo de [security.sql](../../templates/supabase/tests/security.sql).
4. Rode num banco descartável: `templates/supabase/tests/run.sh`.
5. Compatibilidade: o app antigo continua funcionando? Use expandir → migrar → contrair.
6. Aplicar em produção é decisão do dono. Mostre a SQL, o impacto e como voltar, e peça autorização.
7. Depois de aplicar, rode os *advisors* e confira o log.

## Checklist de recusa

- [ ] Tabela em esquema exposto sem RLS
- [ ] `security definer` sem conferir `auth.uid()`
- [ ] `execute` ainda liberado para `public` ou `anon`
- [ ] Moeda, prêmio ou cargo recebido do cliente
- [ ] `service_role` ou chave secreta em código de cliente
- [ ] `drop`, `truncate` ou `update` sem `where`

## Pronto quando

Os testes de ataque passam localmente e a migração foi aplicada com autorização, ou está descrita como **pendente de aplicação**. Mais em [Supabase](../../knowledge/aplicacoes/supabase.md).
