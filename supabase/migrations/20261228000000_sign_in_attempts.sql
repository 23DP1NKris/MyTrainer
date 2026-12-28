-- FP-08: nesekmīgo pieslēgšanās mēģinājumu skaits.
-- Tabulu lieto tikai Edge Function "sign-in" ar servera tiesībām.
create table if not exists public.sign_in_attempts (
  email          text primary key check (char_length(email) <= 254),
  failed         smallint not null default 0,
  last_failed_at timestamptz not null default now(),
  locked_until   timestamptz
);
comment on table public.sign_in_attempts is 'PIESLĒGŠANĀS MĒĢINĀJUMI (FP-08)';
alter table public.sign_in_attempts enable row level security; -- bez politikām: lietotnei nav piekļuves
revoke all on public.sign_in_attempts from anon, authenticated;
grant all on public.sign_in_attempts to service_role;

create or replace function public.sign_in_locked(p_email text)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.sign_in_attempts
                 where email = p_email and locked_until > now())
$$;

-- Pieskaita vienu neveiksmi; atgriež, vai konts tagad ir slēgts uz 15 minūtēm.
create or replace function public.sign_in_failed(p_email text)
returns boolean language plpgsql security definer set search_path = ''
as $$
declare
  v_locked timestamptz;
begin
  insert into public.sign_in_attempts as a (email, failed) values (p_email, 1)
  on conflict (email) do update set
    -- pēc slēguma beigām skaitīšana sākas no jauna
    failed = case when a.locked_until is not null and a.locked_until <= now()
                  then 1 else least(a.failed + 1, 5) end,
    locked_until = case when a.locked_until > now() then a.locked_until
                        when a.locked_until is null and a.failed + 1 >= 5
                        then now() + interval '15 minutes' end,
    last_failed_at = now()
  returning locked_until into v_locked;
  return v_locked is not null and v_locked > now();
end $$;

revoke execute on function public.sign_in_locked(text) from public, anon, authenticated;
revoke execute on function public.sign_in_failed(text) from public, anon, authenticated;
grant execute on function public.sign_in_locked(text) to service_role;
grant execute on function public.sign_in_failed(text) to service_role;
