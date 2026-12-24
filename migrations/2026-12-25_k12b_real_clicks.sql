-- Kameie K12b: brand and page clicks from all Google web clicks, not only from the queries Google shows
-- Why: seo_gsc_query_daily has no anonymised queries, so its click sums are far below real clicks and trends can point the wrong way.
--   console.mv_brand_gsc_daily          clicks / impressions <- seo_gsc_ai_performance 'total' overall_*; position, queries, pages stay on query data.
--                                       A brand's rows start at the first day of the new source: the two sources are never joined into one line.
--   console.mv_page_gsc_28d             clicks / impressions <- 'page' overall_*; position stays on query data. Pages found in only one source are kept.
--                                       Jump-link rows (url#section) add clicks but not impressions: Google counts the same appearance
--                                       again for each section (same rule as public.v_page_change_impact).
--   (both)                              a brand with no rows in the new source yet keeps its query sums
--   open 'drop' alerts                  text rewritten with the new numbers, then console.generate_alerts() closes false ones and opens real ones
--   console_api.conversion_keywords_est a page's conversions are divided by its real clicks; the rest is one row per brand, is_hidden = true
-- The matviews are swapped without CASCADE: dependent views are re-pointed from their own definitions, so columns and grants stay.
-- Run the whole file in the Supabase SQL editor.
begin;
set local lock_timeout = '10s';

create temp table k12b_dep on commit drop as
select distinct v.oid::regclass::text as view_name, pg_get_viewdef(v.oid) as def
  from pg_depend d
  join pg_rewrite r on r.oid = d.objid
  join pg_class v on v.oid = r.ev_class
 where d.classid = 'pg_rewrite'::regclass and v.relkind = 'v'
   and d.refobjid in ('console.mv_brand_gsc_daily'::regclass, 'console.mv_page_gsc_28d'::regclass);

alter materialized view console.mv_brand_gsc_daily rename to mv_brand_gsc_daily_old;
alter materialized view console.mv_page_gsc_28d rename to mv_page_gsc_28d_old;

create materialized view console.mv_brand_gsc_daily as
with q as (
  select brand_id, snapshot_date, search_type, sum(clicks) as clicks, sum(impressions) as impressions,
         round(sum("position" * impressions) / nullif(sum(impressions), 0), 2) as avg_position,
         count(distinct query_norm) as queries, count(distinct page_slug) as pages
    from public.seo_gsc_query_daily
   group by 1, 2, 3
), t as (
  select brand_id, period_start as snapshot_date, search_type, overall_clicks::bigint as clicks, overall_impressions::bigint as impressions
    from public.seo_gsc_ai_performance
   where dimension = 'total' and search_type = 'web' and source = 'api' and period_start = period_end and overall_clicks is not null
)
select t.brand_id, t.snapshot_date, t.search_type, t.clicks, t.impressions, q.avg_position,
       coalesce(q.queries, 0) as queries, coalesce(q.pages, 0) as pages
  from t left join q using (brand_id, snapshot_date, search_type)
union all
select q.brand_id, q.snapshot_date, q.search_type, q.clicks, q.impressions, q.avg_position, q.queries, q.pages
  from q
 where not exists (select 1 from t where t.brand_id = q.brand_id and t.search_type = q.search_type);

create materialized view console.mv_page_gsc_28d as
with tb as (
  select brand_id, max(period_start) as last_day
    from public.seo_gsc_ai_performance
   where dimension = 'total' and search_type = 'web' and source = 'api' and period_start = period_end and overall_clicks is not null
   group by 1
), qb as (
  select brand_id, max(snapshot_date) as last_day from public.seo_gsc_query_daily where search_type = 'web' group by 1
), tu as materialized (
  select a.brand_id, a.dim_value as url,
         sum(a.overall_clicks)      filter (where a.period_start > b.last_day - 28)  as clicks,
         coalesce(sum(a.overall_impressions) filter (where a.period_start > b.last_day - 28 and a.dim_value not like '%#%'), 0)  as impressions,
         sum(a.overall_clicks)      filter (where a.period_start <= b.last_day - 28) as clicks_prev,
         coalesce(sum(a.overall_impressions) filter (where a.period_start <= b.last_day - 28 and a.dim_value not like '%#%'), 0) as impressions_prev
    from tb b join public.seo_gsc_ai_performance a on a.brand_id = b.brand_id and a.period_start > b.last_day - 56
   where a.dimension = 'page' and a.search_type = 'web' and a.source = 'api' and a.period_start = a.period_end
   group by 1, 2
), qu as materialized (
  select g.brand_id, g.page_url as url,
         sum(g.clicks)      filter (where g.snapshot_date > b.last_day - 28)  as clicks,
         sum(g.impressions) filter (where g.snapshot_date > b.last_day - 28)  as impressions,
         sum(g.clicks)      filter (where g.snapshot_date <= b.last_day - 28) as clicks_prev,
         sum(g.impressions) filter (where g.snapshot_date <= b.last_day - 28) as impressions_prev,
         sum(g."position" * g.impressions) filter (where g.snapshot_date > b.last_day - 28) as pos_w
    from qb b join public.seo_gsc_query_daily g on g.brand_id = b.brand_id and g.snapshot_date > b.last_day - 56
   where g.search_type = 'web'
   group by 1, 2
), u as materialized (
  select url, console.url_slug(regexp_replace(url, '[?#].*$', '')) as page_slug
    from (select url from tu union select url from qu) x
), t as (
  select brand_id, page_slug, sum(clicks)::bigint as clicks, sum(impressions)::bigint as impressions,
         sum(clicks_prev)::bigint as clicks_prev, sum(impressions_prev)::bigint as impressions_prev
    from tu join u using (url) group by 1, 2
), q as (
  select brand_id, page_slug, sum(clicks)::bigint as clicks, sum(impressions)::bigint as impressions,
         sum(clicks_prev)::bigint as clicks_prev, sum(impressions_prev)::bigint as impressions_prev,
         sum(pos_w) / nullif(sum(impressions), 0) as pos
    from qu join u using (url) group by 1, 2
)
select brand_id, page_slug,
       coalesce(t.clicks, q.clicks, 0)                     as clicks_28d,
       coalesce(t.impressions, q.impressions, 0)           as impressions_28d,
       round(q.pos, 2)                                     as position_28d,
       coalesce(t.clicks_prev, q.clicks_prev, 0)           as clicks_prev_28d,
       coalesce(t.impressions_prev, q.impressions_prev, 0) as impressions_prev_28d,
       coalesce(tb.last_day, qb.last_day)                  as last_day
  from t full join q using (brand_id, page_slug)
  left join tb using (brand_id)
  left join qb using (brand_id);

do $$
declare v record;
begin
  for v in select * from k12b_dep loop
    execute format('create or replace view %s as %s', v.view_name, v.def);
  end loop;
end $$;

drop materialized view console.mv_brand_gsc_daily_old;   -- no CASCADE: this fails if anything still reads the old one
drop materialized view console.mv_page_gsc_28d_old;
create unique index mv_brand_gsc_daily_uq on console.mv_brand_gsc_daily (brand_id, snapshot_date, search_type);
create unique index mv_page_gsc_28d_uq on console.mv_page_gsc_28d (brand_id, page_slug);
revoke all on console.mv_brand_gsc_daily, console.mv_page_gsc_28d from public, anon, authenticated;

create or replace view console_api.conversion_keywords_est as
with pc as (
  select brand_slug, entry_slug as page_slug, count(*)::numeric as conv
    from console.mv_conv_events
   where brand_slug in (select console.readable_brands()) and entry_channel = 'organic_search'
     and day > (now() at time zone 'Asia/Bangkok')::date - 28
   group by 1, 2
  having count(*) >= 3
), vis as (
  select v.brand_slug, v.page_slug, sum(v.clicks) as clicks
    from console.mv_page_query_28d v join pc using (brand_slug, page_slug)
   group by 1, 2
), pg as (
  select pc.brand_slug, pc.page_slug, pc.conv, coalesce(vis.clicks, 0) as visible,
         greatest(coalesce(g.clicks_28d, 0), coalesce(vis.clicks, 0)) as total
    from pc
    left join vis using (brand_slug, page_slug)
    left join console.mv_page_gsc_28d g on g.brand_id = pc.brand_slug and g.page_slug = pc.page_slug
), r as (
  select pg.brand_slug, q.query_norm, q.query, q.clicks::numeric as clicks, pg.conv * q.clicks / pg.total as est, pg.page_slug, false as is_hidden
    from pg join console.mv_page_query_28d q using (brand_slug, page_slug)
   where q.clicks > 0
  union all
  select brand_slug, '', 'Queries hidden by Google', total - visible, conv * (total - visible) / total, page_slug, true
    from pg where total > visible
)
select brand_slug, query_norm, min(query) as query, sum(clicks)::integer as clicks_28d, round(sum(est), 1) as est_conversions_28d,
       count(*)::integer as pages, (array_agg(page_slug order by est desc))[1] as top_page_slug, is_hidden
  from r
 group by brand_slug, query_norm, is_hidden;

-- open drop alerts carry the old numbers: rewrite them, then let the nightly job close the false ones and open the real ones
update console.alerts a
   set title = 'Clicks down ' || round(100 - 100.0 * g.clicks_28d / g.clicks_prev_28d) || '%: /' || g.page_slug,
       body  = g.clicks_prev_28d || ' → ' || g.clicks_28d || ' clicks (28 days)'
  from console.mv_page_gsc_28d g
 where a.kind = 'drop' and a.resolved_at is null and a.dedupe_key = 'drop:' || g.brand_id || ':' || g.page_slug
   and g.clicks_prev_28d >= 20 and g.clicks_28d <= g.clicks_prev_28d * 0.6;
select console.generate_alerts();

notify pgrst, 'reload schema';
commit;
