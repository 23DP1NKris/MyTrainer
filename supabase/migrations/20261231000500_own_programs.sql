-- Users' own workout programs, and simpler AI limits: 2 photos a day in the
-- free plan, sentences without a limit.
begin;

-- 1–15 exercises, each with its sets and repetitions like program_exercises.
create function public.valid_program_exercises(p jsonb) returns boolean
language sql immutable set search_path to ''
as $$
  select case when jsonb_typeof(p) <> 'array' then false
    when jsonb_array_length(p) not between 1 and 15 then false
    else (select coalesce(bool_and(coalesce(
        jsonb_typeof(e) = 'object'
        and (e ->> 'exercise_id') ~ '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$'
        and (e ->> 'sets') ~ '^([1-9]|10)$'
        and (e ->> 'reps_min') ~ '^([1-9]|[12][0-9]|30)$'
        and (e ->> 'reps_max') ~ '^([1-9]|[12][0-9]|30)$'
        and case when (e ->> 'reps_min') ~ '^[0-9]{1,2}$' and (e ->> 'reps_max') ~ '^[0-9]{1,2}$'
          then (e ->> 'reps_min')::int <= (e ->> 'reps_max')::int else false end, false)), false)
      from jsonb_array_elements(p) e) end
$$;

create table public.user_programs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 60),
  exercises jsonb not null check (public.valid_program_exercises(exercises)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index on public.user_programs (user_id, server_updated_at);
alter table public.user_programs enable row level security;
revoke all on public.user_programs from anon, authenticated;
grant select, insert, update on public.user_programs to authenticated;
create policy "own rows" on public.user_programs for all to authenticated
  using (user_id = auth.uid() and public.is_active())
  with check (user_id = auth.uid() and public.is_active());

create function public.limit_user_programs() returns trigger
language plpgsql set search_path to ''
as $$
begin
  if new.deleted_at is null and (select count(*) from public.user_programs
      where user_id = new.user_id and deleted_at is null and id <> new.id) >= 30 then
    raise exception 'Vienam lietotājam var būt ne vairāk kā 30 savu programmu.' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger user_programs_limit before insert or update on public.user_programs
  for each row execute function public.limit_user_programs();
create trigger user_programs_sync before insert or update on public.user_programs
  for each row execute function public.sync_stamp();

-- Not a foreign key: a workout must reach the server even if its program didn't.
alter table public.workouts add column own_program_id uuid;

-- Only photos are limited; recognize-food no longer asks about sentences.
drop function public.ai_quota(text);
create function public.ai_quota()
returns table(daily_limit integer, used integer, remaining integer)
language sql stable security definer set search_path to ''
as $$
  with l as (
    select value::int as lim from public.system_settings
    where name = case when public.is_premium() then 'ai_daily_limit_premium' else 'ai_daily_limit' end
  ), u as (
    select count(*)::int as n from public.ai_requests
    where user_id = auth.uid() and kind = 'photo'
      and (requested_at at time zone 'Europe/Riga')::date = (now() at time zone 'Europe/Riga')::date
  )
  select l.lim, u.n, greatest(l.lim - u.n, 0) from l, u
$$;
revoke execute on function public.ai_quota() from public, anon;
grant execute on function public.ai_quota() to authenticated;
delete from public.system_settings where name in ('ai_text_limit', 'ai_text_limit_premium');
update public.system_settings set value = '2', updated_at = now()
where name = 'ai_daily_limit' and value = '3';

commit;
