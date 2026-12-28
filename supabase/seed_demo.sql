-- Sample data for the demo account: profile, goals and 30 days of entries.
-- Create the user demo@mytrainer.com first. Does nothing if it already has data.
do $$
declare
  uid uuid := (select id from auth.users where email = 'demo@mytrainer.com');
  today date := (now() at time zone 'Europe/Riga')::date;
  d int; n int; k int := 0; day date; f numeric; wid uuid; pid uuid; pe record; w numeric;
  goal record; weight numeric; slope numeric;
begin
  if uid is null then raise exception 'Create the user demo@mytrainer.com first'; end if;
  if exists (select 1 from public.food_entries where user_id = uid) then return; end if;

  -- What the user has already filled in stays.
  update public.profiles set username = coalesce(username, 'demo_user'),
    gender = coalesce(gender, 'male'), birth_date = coalesce(birth_date, '2000-05-14'),
    height_cm = coalesce(height_cm, 181), activity_level = coalesce(activity_level, 'moderate'),
    weight_goal = coalesce(weight_goal, 'lose'), workouts_per_week = coalesce(workouts_per_week, 3),
    leaderboard_consent = true where id = uid;
  -- The past follows the user's own goals and weight, if there are any.
  select kcal, protein_g, carbs_g, fat_g, water_ml into goal from public.nutrition_goals
    where user_id = uid and deleted_at is null order by valid_from desc limit 1;
  insert into public.nutrition_goals (user_id, kcal, protein_g, carbs_g, fat_g, water_ml, valid_from)
    values (uid, coalesce(goal.kcal, 2200), coalesce(goal.protein_g, 150), coalesce(goal.carbs_g, 250),
            coalesce(goal.fat_g, 70), coalesce(goal.water_ml, 2500), today - 30);
  weight := coalesce((select weight_kg from public.weight_measurements
    where user_id = uid and deleted_at is null order by measured_on desc limit 1), 82.4);
  slope := (select case weight_goal when 'gain' then -0.04 when 'lose' then 0.04 else 0 end
    from public.profiles where id = uid);

  for d in reverse 30..0 loop
    day := today - d;
    f := (0.88 + (d * 7 % 10) * 0.025) * coalesce(goal.kcal, 2200) / 2200; -- portions differ a little from day to day
    insert into public.food_entries
      (user_id, source, name, entry_date, meal, amount, unit, kcal, protein_g, carbs_g, fat_g)
    select uid, 'ai', x.name, day, x.meal::meal_type, round(x.g * f), 'g',
      round(x.kcal * f), round(x.p * f, 1), round(x.c * f, 1), round(x.fat * f, 1)
    from (values
      ('Auzu pārslas ar banānu', 'breakfast', 350, 430, 14, 74, 9),
      ('Vistas fileja ar rīsiem', 'lunch', 450, 640, 52, 78, 12),
      ('Grieķu jogurts ar ogām', 'snack', 250, 220, 20, 24, 6),
      ('Lasis ar kartupeļiem', 'dinner', 430, 650, 42, 52, 29),
      ('Rieksti', 'snack', 30, 180, 5, 6, 15)
    ) as x(name, meal, g, kcal, p, c, fat)
    where d > 0 or x.meal = 'breakfast';
    insert into public.water_entries (user_id, amount_ml, consumed_at)
    select uid, 500, (day + make_time(h, 0, 0)) at time zone 'Europe/Riga'
    from unnest(array[8, 11, 14, 17, 20]) h
    where (day + make_time(h, 0, 0)) at time zone 'Europe/Riga' <= now() and (d % 4 > 0 or h < 17);
    if d % 5 = 0 then
      insert into public.weight_measurements (user_id, measured_on, weight_kg)
        values (uid, day, round(weight + d * slope + (d % 2) * 0.3, 1))
        on conflict do nothing;
    end if;

    if d > 0 and d % 7 in (1, 3, 6) then
      select id into pid from public.workout_programs order by name
        offset k % (select count(*) from public.workout_programs) limit 1;
      insert into public.workouts (user_id, program_id, started_at, ended_at)
        values (uid, pid, (day + time '18:00') at time zone 'Europe/Riga',
                (day + time '18:55') at time zone 'Europe/Riga')
        returning id into wid;
      n := 0;
      for pe in select p.*, e.type, coalesce(e.weight_step, 0) as step from public.program_exercises p
          join public.exercises e on e.id = p.exercise_id where p.program_id = pid order by p.position loop
        w := case when pe.type = 'weighted' then pe.step * (12 + k / 3) else 0 end;
        insert into public.workout_sets
          (workout_id, user_id, exercise_id, set_number, weight_kg, reps, rpe, completed)
        select wid, uid, pe.exercise_id, n + s, w,
          least(pe.reps_max, pe.reps_min + (k + s) % 3), 7 + s % 3, true
        from generate_series(1, pe.sets) s;
        n := n + pe.sets;
      end loop;
      k := k + 1;
    end if;
  end loop;
end $$;
