-- Kameie K12d: tracked keyword ranks from the daily Search Console table
-- Why: the tracked ranks were read from seo_x_ads_keywords_x_url_daily_logs, which stopped being written in early November 2026.
-- Rules (approved by the operator 2026-12-25):
--   1. rank = average position over a rolling 28 days weighted by impressions: sum(position * impressions) / sum(impressions),
--      over every query spelling and page row that shares the match key
--   2. first page = rank <= 10, no minimum number of impressions
--   3. confidence is separate: 10+ impressions in the 28 days = confirmed, fewer = low data (still counted). 10 is our own threshold.
--   4. a tracked keyword with no matching query = no data in Google, never "not ranking"
-- Objects:
--   console.kw_key(norm)            match key on top of public.seo_kw_norm: also ignores spaces and hyphens
--   console.mv_tracked_kw_daily     new: one row per brand, match key and day; pos_w = sum(position * impressions)
--   console.mv_rank_dist_daily      'tracked' lens = rolling 28 days, each key once; total = all tracked keys, ranked = keys found;
--                                   low_* = how many of the bucket are low data. 'gsc' lens is unchanged: best position on one day, so
--                                   the two lenses are not comparable (labelled in the UI).
--   console.mv_keyword_rank_28d     last 28 loaded days vs the 28 before; only keywords found in either window have a row
--   console_api.keyword_rank_history  daily weighted position from the new matview
--   console_api.rank_distribution, keyword_movers  same columns plus low_* / impressions_28d at the end
-- The old log is not used at all, so no line mixes two sources; history starts at the brand's first loaded Search Console day.
-- "Not found" does not mean "not ranking": Google hides rare queries and reports only queries with impressions.
-- The matviews are swapped without CASCADE: dependent views are re-pointed from their own definitions, so columns and grants stay.
-- Run the whole file in the Supabase SQL editor.
begin;
set local lock_timeout = '10s';
set local statement_timeout = '10min';
set local work_mem = '128MB';

create function console.kw_key(norm text) returns text
language sql immutable parallel safe as -- no SET clause: it would stop inlining over 2M+ rows
$$ select nullif(translate(norm, ' -‐‑‒–—―', ''), '') $$;
revoke all on function console.kw_key(text) from public, anon;
grant execute on function console.kw_key(text) to authenticated;

create temp table k12d_dep on commit drop as
select distinct v.oid::regclass::text as view_name, pg_get_viewdef(v.oid) as def
  from pg_depend d
  join pg_rewrite r on r.oid = d.objid
  join pg_class v on v.oid = r.ev_class
 where d.classid = 'pg_rewrite'::regclass and v.relkind = 'v'
   and d.refobjid in ('console.mv_rank_dist_daily'::regclass, 'console.mv_keyword_rank_28d'::regclass);

alter materialized view console.mv_rank_dist_daily rename to mv_rank_dist_daily_old;
alter materialized view console.mv_keyword_rank_28d rename to mv_keyword_rank_28d_old;

-- 122 days of tracked chart + 27 days so the first 28-day window is full
create materialized view console.mv_tracked_kw_daily as
with mk as materialized (
  select distinct b.brand_slug, console.kw_key(public.seo_kw_norm(m.keyword)) as kw_key
    from public.seo_x_ads_keywords_contextual_master m
    join public.brands b on b.brand_name = m.brand
), d as materialized (
  select g.brand_id as brand_slug, mk.kw_key, g.snapshot_date as day,
         sum(g."position" * g.impressions)                              as pos_w,
         sum(g.clicks)::int                                             as clicks,
         sum(g.impressions)::int                                        as impressions,
         (array_agg(g.page_url order by g.impressions desc, g."position", g.page_url))[1] as url
    from public.seo_gsc_query_daily g
    join mk on mk.brand_slug = g.brand_id and mk.kw_key = console.kw_key(g.query_norm)
   where g.search_type = 'web' and g.snapshot_date > current_date - 150 and g.impressions > 0
   group by 1, 2, 3
), u as materialized (
  select url, console.url_slug(regexp_replace(url, '[?#].*$', '')) as page_slug from (select distinct url from d) x
)
select d.brand_slug, d.kw_key, d.day, d.pos_w, d.clicks, d.impressions, u.page_slug
  from d left join u using (url);
create unique index mv_tracked_kw_daily_uq on console.mv_tracked_kw_daily (brand_slug, kw_key, day);
revoke all on console.mv_tracked_kw_daily from public, anon, authenticated;
analyze console.mv_tracked_kw_daily;

create materialized view console.mv_rank_dist_daily as
with k as (
  select b.brand_slug, count(distinct console.kw_key(public.seo_kw_norm(m.keyword))) as total
    from public.seo_x_ads_keywords_contextual_master m
    join public.brands b on b.brand_name = m.brand
   group by 1
), span as (
  select brand_id as brand_slug, min(snapshot_date) as first_day, max(snapshot_date) as last_day
    from public.seo_gsc_query_daily where search_type = 'web' group by 1
), cal as (
  -- a brand with less than 28 loaded days gets one row, its last day
  select k.brand_slug, k.total, s.day::date as day
    from k join span using (brand_slug),
         generate_series(greatest(least(span.first_day + 27, span.last_day), current_date - 122), span.last_day, interval '1 day') as s(day)
), t as (
  -- each daily row counts in the 28 windows that contain it (much faster than joining on a day range)
  select r.brand_slug, r.day + i as day, r.kw_key,
         sum(r.pos_w) / sum(r.impressions) as pos, sum(r.impressions) as impressions
    from console.mv_tracked_kw_daily r cross join generate_series(0, 27) as i
   group by 1, 2, 3
), q as (
  select brand_id as brand_slug, snapshot_date as day, query_norm, min("position") as pos
    from public.seo_gsc_query_daily
   where search_type = 'web' and snapshot_date > current_date - 200 and query_norm is not null
   group by 1, 2, 3
), b as materialized (
  -- counted before the calendar join, so the planner never joins millions of rows to it
  select lens, brand_slug, day,
         count(*) filter (where pos <= 3)                as b1_3,
         count(*) filter (where pos > 3 and pos <= 10)   as b4_10,
         count(*) filter (where pos > 10 and pos <= 20)  as b11_20,
         count(*) filter (where pos > 20 and pos <= 40)  as b21_40,
         count(*) filter (where pos > 40 and pos <= 100) as b41_100,
         count(pos)                                      as ranked,
         count(*)                                        as total,
         count(*) filter (where impressions < 10 and pos <= 3)                as low_1_3,
         count(*) filter (where impressions < 10 and pos > 3 and pos <= 10)   as low_4_10,
         count(*) filter (where impressions < 10 and pos > 10 and pos <= 20)  as low_11_20,
         count(*) filter (where impressions < 10 and pos > 20 and pos <= 40)  as low_21_40,
         count(*) filter (where impressions < 10 and pos > 40 and pos <= 100) as low_41_100
    from (select 'tracked'::text as lens, brand_slug, day, pos, impressions from t
          union all
          select 'gsc'::text, brand_slug, day, pos, null from q) x
   group by 1, 2, 3
)
select lens, brand_slug, day, b1_3, b4_10, b11_20, b21_40, b41_100, ranked, total,
       null::bigint as low_1_3, null::bigint as low_4_10, null::bigint as low_11_20, null::bigint as low_21_40, null::bigint as low_41_100
  from b where lens = 'gsc'
union all
select 'tracked'::text, c.brand_slug, c.day, coalesce(b.b1_3, 0), coalesce(b.b4_10, 0), coalesce(b.b11_20, 0),
       coalesce(b.b21_40, 0), coalesce(b.b41_100, 0), coalesce(b.ranked, 0), c.total,
       coalesce(b.low_1_3, 0), coalesce(b.low_4_10, 0), coalesce(b.low_11_20, 0), coalesce(b.low_21_40, 0), coalesce(b.low_41_100, 0)
  from cal c left join b on b.lens = 'tracked' and b.brand_slug = c.brand_slug and b.day = c.day;

create materialized view console.mv_keyword_rank_28d as
with span as (
  select brand_id as brand_slug, min(snapshot_date) as first_day, max(snapshot_date) as last_day
    from public.seo_gsc_query_daily where search_type = 'web' group by 1
), w as (
  select r.brand_slug, r.kw_key, r.day > s.last_day - 28 as cur, max(r.day) as day,
         round(sum(r.pos_w) / sum(r.impressions), 4) as pos, sum(r.impressions) as impressions,
         (array_agg(r.page_slug order by r.impressions desc, r.day desc))[1] as page_slug
    from console.mv_tracked_kw_daily r
    join span s using (brand_slug)
   where r.day > s.last_day - 28
      or (r.day > s.last_day - 56 and s.first_day <= s.last_day - 55) -- compare only with a full window
   group by 1, 2, 3
), x as (
  select brand_slug, kw_key, n.page_slug, n.pos as rank_now, n.day as day_now, p.pos as rank_prev, p.day as day_prev, n.impressions
    from (select * from w where cur) n
    full join (select * from w where not cur) p using (brand_slug, kw_key)
)
select x.brand_slug, m.fingerprint as keyword_fp, m.keyword, x.page_slug, x.rank_now, x.day_now, x.rank_prev, x.day_prev, x.impressions as impressions_28d
  from public.seo_x_ads_keywords_contextual_master m
  join public.brands b on b.brand_name = m.brand
  join x on x.brand_slug = b.brand_slug and x.kw_key = console.kw_key(public.seo_kw_norm(m.keyword));

-- re-point the dependent views (rank_distribution, keyword_movers, plan_pages)
do $$
declare v record;
begin
  for v in select * from k12d_dep loop
    execute format('create or replace view %s as %s', v.view_name, v.def);
  end loop;
end $$;

-- new columns at the end only
create or replace view console_api.rank_distribution as
select brand_slug, lens, day, b1_3, b4_10, b11_20, b21_40, b41_100, ranked, total, low_1_3, low_4_10, low_11_20, low_21_40, low_41_100
  from console.mv_rank_dist_daily
 where brand_slug in (select console.readable_brands());

create or replace view console_api.keyword_movers as
select r.brand_slug, r.keyword_fp, r.keyword, r.page_slug, r.rank_now, r.day_now, r.rank_prev, r.day_prev,
       r.rank_prev - r.rank_now as delta,            -- positive = moved up
       k.volume, k.search_intent, k.entity_name, r.impressions_28d
  from console.mv_keyword_rank_28d r
  left join console.mv_keyword_pool k on k.brand_slug = r.brand_slug and k.keyword_fp = r.keyword_fp
 where r.brand_slug in (select console.readable_brands());

create or replace view console_api.keyword_rank_history as
select b.brand_slug, m.fingerprint as keyword_fp, r.day, round(r.pos_w / r.impressions, 2) as ranking, r.clicks, r.impressions, r.page_slug
  from public.seo_x_ads_keywords_contextual_master m
  join public.brands b on b.brand_name = m.brand
  join console.mv_tracked_kw_daily r on r.brand_slug = b.brand_slug and r.kw_key = console.kw_key(public.seo_kw_norm(m.keyword))
 where b.brand_slug in (select console.readable_brands());

drop materialized view console.mv_rank_dist_daily_old;
drop materialized view console.mv_keyword_rank_28d_old;

create unique index mv_rank_dist_daily_brand_slug_lens_day_idx on console.mv_rank_dist_daily (brand_slug, lens, day);
create unique index mv_keyword_rank_28d_brand_slug_keyword_fp_idx on console.mv_keyword_rank_28d (brand_slug, keyword_fp);
revoke all on console.mv_rank_dist_daily, console.mv_keyword_rank_28d from public, anon, authenticated;

-- Nightly refresh: the rank matviews get their own function and job. Together with the other plan matviews they could pass the server's
-- 120 s statement_timeout and roll everything back. The timeout is raised in the job's command: a SET on the function comes too late.
create or replace function console.refresh_plan_mvs() returns void
language plpgsql security definer set search_path = '' as $$
begin
  refresh materialized view concurrently console.mv_page_query_28d;
  refresh materialized view concurrently console.mv_page_ga4_28d;
end $$;

create function console.refresh_rank_mvs() returns void
language plpgsql security definer set search_path = '' set work_mem = '128MB' as $$
begin
  refresh materialized view concurrently console.mv_tracked_kw_daily; -- first: the next two read it
  refresh materialized view concurrently console.mv_rank_dist_daily;
  refresh materialized view concurrently console.mv_keyword_rank_28d;
end $$;
revoke all on function console.refresh_rank_mvs() from public, anon, authenticated;
select cron.schedule('kameie-refresh-rank-mvs', '10 1 * * *', $$set statement_timeout = '10min'; select console.refresh_rank_mvs()$$);

commit;

-- Run these two lines once after the migration: they do the first refresh and show how long it takes ("Execution Time").
-- set statement_timeout = '10min';
-- explain (analyze, costs off) select console.refresh_rank_mvs();

-- After the first night, how long the refresh took:
-- select d.status, d.start_time, d.end_time - d.start_time as took, d.return_message
--   from cron.job_run_details d join cron.job j using (jobid)
--  where j.jobname = 'kameie-refresh-rank-mvs' order by d.start_time desc limit 3;
