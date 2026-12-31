-- The free and the Premium plan: how many photos and sentences the AI may
-- read for a user each day. Premium has no real payment yet, so it can only be
-- started as a demonstration; the setting demo_premium turns that off.
begin;

create table public.subscriptions (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  until timestamptz not null,
  demo boolean not null default true,
  started_at timestamptz not null default now()
);
alter table public.subscriptions enable row level security;
-- Users only read their own row; the functions below write it.
revoke all on public.subscriptions from anon, authenticated;
grant select on public.subscriptions to authenticated;
create policy "subscriptions: read own" on public.subscriptions
  for select to authenticated using (user_id = (select auth.uid()));

alter table public.ai_requests add column kind text not null default 'photo'
  check (kind in ('photo', 'text'));

insert into public.system_settings (name, value, description) values
  ('ai_daily_limit_premium', '30', 'Premium: ēdiena foto dienā'),
  ('ai_text_limit', '10', 'Bezmaksas plāns: MI saprasti teikumi dienā'),
  ('ai_text_limit_premium', '100', 'Premium: MI saprasti teikumi dienā'),
  ('demo_premium', 'on', 'Premium var ieslēgt bez maksas demonstrācijai (on/off)')
on conflict (name) do nothing;
update public.system_settings set value = '3', updated_at = now()
where name = 'ai_daily_limit' and value = '20';

create function public.is_premium() returns boolean
language sql stable security definer set search_path to ''
as $$ select exists (select 1 from public.subscriptions
                     where user_id = auth.uid() and until > now()) $$;

drop function public.ai_quota();
create function public.ai_quota(p_kind text default 'photo')
returns table(daily_limit integer, used integer, remaining integer)
language sql stable security definer set search_path to ''
as $$
  with l as (
    select value::int as lim from public.system_settings
    where name = (case when p_kind = 'text' then 'ai_text_limit' else 'ai_daily_limit' end)
              || (case when public.is_premium() then '_premium' else '' end)
  ), u as (
    select count(*)::int as n from public.ai_requests
    where user_id = auth.uid() and kind = p_kind
      and (requested_at at time zone 'Europe/Riga')::date = (now() at time zone 'Europe/Riga')::date
  )
  select l.lim, u.n, greatest(l.lim - u.n, 0) from l, u
$$;

create function public.start_demo_premium() returns timestamptz
language plpgsql security definer set search_path to ''
as $$
declare v_until timestamptz := now() + interval '1 month';
begin
  if not public.is_active() then
    raise exception 'not active' using errcode = '42501';
  end if;
  if (select value from public.system_settings where name = 'demo_premium') is distinct from 'on' then
    raise exception 'demo is off' using errcode = '42501';
  end if;
  insert into public.subscriptions (user_id, until, demo) values (auth.uid(), v_until, true)
  on conflict (user_id) do update set until = excluded.until, started_at = now()
    where subscriptions.demo;
  return v_until;
end $$;

create function public.end_demo_premium() returns void
language sql security definer set search_path to ''
as $$ delete from public.subscriptions where user_id = auth.uid() and demo $$;

revoke execute on function public.is_premium(), public.ai_quota(text),
  public.start_demo_premium(), public.end_demo_premium() from public, anon;
grant execute on function public.is_premium(), public.ai_quota(text),
  public.start_demo_premium(), public.end_demo_premium() to authenticated;

commit;
