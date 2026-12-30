-- Product search by words instead of one exact phrase, and products whose
-- maker publishes values per portion but not the portion's weight.

alter table public.products
  add column if not exists weight_estimated boolean not null default false;
comment on column public.products.weight_estimated is
  'serving_g is an estimate; the values of one whole portion are exact.';

-- FP-17. Every element of p_words must match the name or the manufacturer. An
-- element may hold alternatives separated by "|": the first is what the user
-- typed and may be anywhere in a word, the others (the same food in another
-- language) must start a word.
create or replace function public.find_products(
  p_words text[], p_category public.product_category default null)
returns setof public.products
language sql stable
set search_path to ''
as $$
  with words as (
    select n, a.alt, a.i
    from unnest(p_words[1:8]) with ordinality w(word, n)
    cross join lateral (
      select regexp_replace(translate(public.normalize_text(x), '''’', ''), '[^[:alnum:]]+', ' ', 'g') as alt, i
      from unnest((string_to_array(left(w.word, 600), '|'))[1:40]) with ordinality u(x, i)
    ) a
    where btrim(a.alt) <> ''
  ), texts as (
    select p.id,
      ' ' || regexp_replace(translate(public.normalize_text(p.name), '''’', ''), '[^[:alnum:]]+', ' ', 'g') as name,
      ' ' || regexp_replace(translate(public.normalize_text(p.name || ' ' || coalesce(p.manufacturer, '')), '''’', ''),
        '[^[:alnum:]]+', ' ', 'g') as whole
    from public.products p
    where p.status = 'approved' and (p_category is null or p.category = p_category)
  ), hits as (
    select t.id, w.n,
      max(case when strpos(t.name, ' ' || w.alt) = 1 then 3
               when strpos(t.name, ' ' || w.alt) > 0 then 2
               else 1 end) as score
    from texts t
    join words w on strpos(t.whole, ' ' || w.alt) > 0 or (w.i = 1 and strpos(t.whole, w.alt) > 0)
    group by t.id, w.n
  )
  select p.*
  from (select id, sum(score) as score from hits group by id
        having count(*) = (select count(distinct n) from words)) h
  join public.products p on p.id = h.id
  order by h.score desc, length(p.name), p.name
  limit 30
$$;

revoke all on function public.find_products(text[], public.product_category) from public, anon;
grant execute on function public.find_products(text[], public.product_category) to authenticated;
