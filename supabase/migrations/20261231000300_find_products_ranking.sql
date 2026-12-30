-- "apple" no longer finds the translation "Pineapple", and "milk" lists milk
-- before products that only have the word in their name.
create or replace function public.find_products(
  p_words text[], p_category public.product_category default null)
returns setof public.products
language sql stable
set search_path to ''
as $$
  with words as materialized (
    select n, a.alt, a.i
    from unnest(p_words[1:8]) with ordinality w(word, n)
    cross join lateral (
      select regexp_replace(translate(public.normalize_text(x), '''’', ''), '[^[:alnum:]]+', ' ', 'g') as alt, i
      from unnest((string_to_array(left(w.word, 600), '|'))[1:40]) with ordinality u(x, i)
    ) a
    where btrim(a.alt) <> ''
  ), texts as materialized (
    select p.id,
      ' ' || regexp_replace(translate(public.normalize_text(p.name || ' ' || coalesce(p.aliases, '')), '''’', ''), '[^[:alnum:]]+', ' ', 'g') as name,
      ' ' || regexp_replace(translate(public.normalize_text(concat_ws(' ', p.name, p.manufacturer, p.aliases)), '''’', ''),
        '[^[:alnum:]]+', ' ', 'g') as whole,
      regexp_replace(translate(public.normalize_text(concat_ws(' ', p.name, p.manufacturer)), '''’', ''),
        '[^[:alnum:]]+', ' ', 'g') as own
    from public.products p
    where p.status = 'approved' and (p_category is null or p.category = p_category)
  ), hits as (
    select t.id, w.n,
      max(case when strpos(t.name, ' ' || w.alt) = 1 then 3
               when strpos(t.name, ' ' || w.alt) > 0 then 2
               else 1 end + case when w.i = 1 and strpos(t.whole || ' ', ' ' || w.alt || ' ') > 0 then 0.5 else 0 end) as score
    from texts t
    join words w on strpos(t.whole, ' ' || w.alt) > 0 or (w.i = 1 and strpos(t.own, w.alt) > 0)
    group by t.id, w.n
  )
  select p.*
  from (select id, sum(score) as score from hits group by id
        having count(*) = (select count(distinct n) from words)) h
  join public.products p on p.id = h.id
  order by p.aliases is null, h.score desc, length(p.name), p.name
  limit 30
$$;
