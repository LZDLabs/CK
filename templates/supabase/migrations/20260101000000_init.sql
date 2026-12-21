-- Carteira de pontos: o cliente lê a própria linha e NUNCA escreve direto.
-- Toda escrita passa por função que confere quem chama.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null unique check (username ~ '^[A-Za-z0-9_]{3,16}$'),
  created_at timestamptz not null default now()
);

create table public.wallets (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  points bigint not null default 0 check (points >= 0)
);

-- Razão: histórico imutável + idempotência (a mesma recompensa não entra duas vezes).
create table public.point_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  amount bigint not null check (amount <> 0),
  reason text not null check (length(reason) between 1 and 64),
  request_id uuid not null unique,
  created_at timestamptz not null default now()
);
create index point_events_user_idx on public.point_events (user_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.wallets enable row level security;
alter table public.point_events enable row level security;

-- `(select auth.uid())` é avaliado uma vez por consulta, não uma vez por linha.
create policy profiles_read on public.profiles for select to authenticated using (true);
create policy wallets_read_own on public.wallets for select to authenticated using (user_id = (select auth.uid()));
create policy events_read_own on public.point_events for select to authenticated using (user_id = (select auth.uid()));

-- RLS filtra linhas; GRANT decide a operação. Os dois são necessários.
revoke all on public.profiles, public.wallets, public.point_events from anon, authenticated;
grant select on public.profiles, public.wallets, public.point_events to authenticated;

create function public.create_profile(p_username text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  insert into public.profiles (id, username) values (v_user, p_username);
  insert into public.wallets (user_id) values (v_user);
end $$;

-- Só o servidor (service_role) credita ou debita.
create function public.award_points(p_user uuid, p_amount bigint, p_reason text, p_request uuid) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  v_points bigint;
begin
  insert into public.point_events (user_id, amount, reason, request_id)
    values (p_user, p_amount, p_reason, p_request)
    on conflict (request_id) do nothing;
  if not found then
    -- Repetição: devolve o saldo sem creditar de novo, mas só se for o MESMO pedido.
    if not exists (select 1 from public.point_events e
                   where e.request_id = p_request and e.user_id = p_user and e.amount = p_amount) then
      raise exception 'request_id_reused' using errcode = '22023';
    end if;
    select w.points into strict v_points from public.wallets w where w.user_id = p_user;
    return v_points;
  end if;
  -- UPDATE relativo é atômico; ler o saldo e gravar depois perderia créditos simultâneos.
  update public.wallets w set points = w.points + p_amount where w.user_id = p_user returning w.points into strict v_points;
  return v_points;
end $$;

-- Funções nascem executáveis por PUBLIC: sem este revoke qualquer um se daria pontos.
revoke execute on function public.create_profile(text) from public, anon;
revoke execute on function public.award_points(uuid, bigint, text, uuid) from public, anon, authenticated;
grant execute on function public.create_profile(text) to authenticated;
grant execute on function public.award_points(uuid, bigint, text, uuid) to service_role;
