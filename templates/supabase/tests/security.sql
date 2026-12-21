-- Tenta burlar as regras como um jogador faria. Qualquer falha aborta com erro.
\set ON_ERROR_STOP on
begin;
insert into auth.users values ('00000000-0000-0000-0000-00000000000a'), ('00000000-0000-0000-0000-00000000000b');

-- expect_error(comando, sqlstate): falha se o comando passar ou der OUTRO erro.
create function pg_temp.expect_error(cmd text, code text) returns void language plpgsql as $$
begin
  begin
    execute cmd;
  exception when others then
    if sqlstate = code then return; end if;
    raise exception 'esperava %, veio % (%) em: %', code, sqlstate, sqlerrm, cmd;
  end;
  raise exception 'deveria ter falhado: %', cmd;
end $$;
grant execute on function pg_temp.expect_error(text, text) to anon, authenticated;

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000b';
select public.create_profile('bia');
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000a';
select public.create_profile('ana');

select pg_temp.expect_error('update public.wallets set points = 999', '42501');
select pg_temp.expect_error('insert into public.point_events (user_id, amount, reason, request_id) values (auth.uid(), 5, ''x'', gen_random_uuid())', '42501');
select pg_temp.expect_error('select public.award_points(auth.uid(), 5, ''hack'', gen_random_uuid())', '42501');
do $$ begin
  if (select count(*) from public.wallets) <> 1 then raise exception 'RLS: vê carteira alheia'; end if;
end $$;

set local role anon;
select pg_temp.expect_error('select * from public.profiles', '42501');
select pg_temp.expect_error('select public.create_profile(''anon'')', '42501');

set local role service_role;
do $$
declare a uuid := '00000000-0000-0000-0000-00000000000a'; r uuid := '11111111-1111-1111-1111-111111111111';
begin
  if public.award_points(a, 50, 'match', r) <> 50 then raise exception 'crédito'; end if;
  if public.award_points(a, 50, 'match', r) <> 50 then raise exception 'repetição creditou de novo'; end if;
  begin
    perform public.award_points(a, 70, 'match', r);
    raise exception 'aceitou request_id com outro valor';
  exception when sqlstate '22023' then null; end;
  begin
    perform public.award_points(a, -60, 'shop', gen_random_uuid());
    raise exception 'saldo ficou negativo';
  exception when check_violation then null; end;
end $$;
rollback;
\echo 'supabase: regras de acesso e idempotência OK'
