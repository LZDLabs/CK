# Supabase

PostgreSQL gerenciado com autenticação, API e funções. Projeto base testado: [template Supabase](../../templates/supabase/migrations/20260101000000_init.sql).

## Conceitos

- **PostgreSQL exposto pela rede**: o cliente fala com o banco via PostgREST. A segurança está **no banco**, não no app.
- **Chaves**: *publishable* (ou `anon`) é pública e obedece à RLS; *secret* (ou `service_role`) **ignora a RLS** e só existe em servidor.
- **RLS + GRANT**: o GRANT libera a operação, a política filtra as linhas. Sem RLS, uma tabela com GRANT em `public` é aberta a todos.
- **RPC**: função SQL chamável pela API. Com `security definer`, roda com o poder do dono; por isso valida `auth.uid()` e fixa `search_path = ''`.
- **Edge Functions** (Deno): segredos, webhooks e integração externa.
- **Realtime e Storage** têm autorização própria por políticas.

## Exemplo

O padrão "cliente lê, função escreve", reduzido. A versão completa roda contra PostgreSQL 17 em [security.sql](../../templates/supabase/tests/security.sql):

```sql
alter table public.wallets enable row level security;
create policy wallets_read_own on public.wallets for select to authenticated
  using (user_id = (select auth.uid()));
revoke all on public.wallets from anon, authenticated;
grant select on public.wallets to authenticated;

create function public.claim_daily() returns bigint
language plpgsql security definer set search_path = '' as $$
declare v_points bigint;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  -- Condição e gravação no mesmo comando: dois toques simultâneos rendem um prêmio.
  update public.wallets set points = points + 50, last_daily = current_date
    where user_id = auth.uid() and last_daily is distinct from current_date
    returning points into v_points;
  if not found then raise exception 'already_claimed' using errcode = 'P0001'; end if;
  return v_points;
end $$;
revoke execute on function public.claim_daily() from public, anon;
grant execute on function public.claim_daily() to authenticated;
```

Rode os testes localmente com `templates/supabase/tests/run.sh`.

## Padrões recomendados

- Tabelas internas em um esquema não exposto (`private`).
- Migrações em `supabase/migrations/`, aplicadas só por CLI ou CI. Mudou pelo painel? Traga com `supabase db pull`.
- Teste **como atacante**: papel `authenticated`, tentando ler e gravar o que não deve.
- Índice em toda coluna usada por política RLS.
- Rode os *advisors* de segurança e desempenho depois de cada migração.
- Edge Function: valide método, corpo e identidade; compare segredos em tempo constante; não devolva o erro do banco.

## Erros comuns

- Esquecer que funções nascem executáveis por `PUBLIC`.
- *Views* ignoram a RLS de quem consulta, salvo com `security_invoker = true`.
- Política com dado de `user_metadata`: o próprio usuário edita esse campo. Use `app_metadata` ou uma tabela.
- `using (true)` em `update` ou `delete`.
- Confiar em `--no-verify-jwt` sem outra autenticação.
- Editar migração já aplicada.

## Limitações

O teste local imita só `auth.uid()` e os papéis; Auth, Storage, Realtime e PostgREST reais pedem `supabase start` (Docker) ou um projeto de desenvolvimento. Projetos gratuitos pausam por inatividade: veja os limites atuais na página de preços.

## Referências

- [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security) · [Chaves de API](https://supabase.com/docs/guides/api/api-keys) · [Edge Functions](https://supabase.com/docs/guides/functions)
- [Migrações](https://supabase.com/docs/guides/deployment/database-migrations) · [Advisors](https://supabase.com/docs/guides/database/database-advisors) · [CREATE FUNCTION com segurança](https://www.postgresql.org/docs/current/sql-createfunction.html)
