-- Kameie K12a: Google AI panel (clicks from AI Overviews + AI Mode), read from public.seo_gsc_ai_performance (DR-088, TV-043)
--   console_api.ai_google_weekly   brand x week (Monday to Sunday), from the brand totals
--   console_api.ai_google_pages    brand x page, last 28 loaded days vs the 28 before; pages shown in AI at least once
-- Rules:
--   ai_clicks are a SUBSET of all_clicks (every Google web click): never add them.
--   search type web only; CTR and share are recomputed from sums; page rows can add up to slightly more than the total.
--   Google gives no query and no position for AI results.
-- URLs are matched with console.url_slug (K11b), so each language version keeps its own numbers.
-- The base table keeps RLS on with no grants: these owner views filter by console.readable_brands().
-- New views only; no table or row is changed. Run the whole file in the Supabase SQL editor.
begin;

create or replace view console_api.ai_google_weekly as
select a.brand_id as brand_slug,
       date_trunc('week', a.period_start)::date as week_start,
       count(*)::int                            as days,
       count(*) = 7                             as complete,
       sum(a.clicks)                            as ai_clicks,
       sum(a.impressions)                       as ai_impressions,
       round(sum(a.clicks)::numeric / nullif(sum(a.impressions), 0), 4)    as ai_ctr,
       sum(a.overall_clicks)                    as all_clicks,
       round(sum(a.clicks)::numeric / nullif(sum(a.overall_clicks), 0), 4) as ai_share
  from public.seo_gsc_ai_performance a
 where a.dimension = 'total' and a.search_type = 'web' and a.source = 'api' and a.period_start = a.period_end
   and a.brand_id in (select console.readable_brands())
 group by 1, 2;

create or replace view console_api.ai_google_pages as
with bounds as (
  select brand_id, min(period_start) as first_day, max(period_start) as last_day
    from public.seo_gsc_ai_performance
   where dimension = 'total' and search_type = 'web' and source = 'api' and period_start = period_end
     and brand_id in (select console.readable_brands())
   group by brand_id
), url as (
  select a.brand_id, b.last_day, b.first_day <= b.last_day - 55 as full_prev, a.dim_value,
         sum(a.clicks)         filter (where a.period_start > b.last_day - 28)  as ai_clicks,
         sum(a.impressions)    filter (where a.period_start > b.last_day - 28)  as ai_impressions,
         sum(a.overall_clicks) filter (where a.period_start > b.last_day - 28)  as all_clicks,
         sum(a.clicks)         filter (where a.period_start <= b.last_day - 28) as ai_clicks_prev,
         sum(a.impressions)    filter (where a.period_start <= b.last_day - 28) as ai_impressions_prev
    from bounds b
    join public.seo_gsc_ai_performance a on a.brand_id = b.brand_id and a.period_start > b.last_day - 56
   where a.dimension = 'page' and a.search_type = 'web' and a.source = 'api' and a.period_start = a.period_end
   group by 1, 2, 3, 4
  having sum(a.impressions) filter (where a.period_start > b.last_day - 28) > 0
      or sum(a.impressions) filter (where a.period_start <= b.last_day - 28) > 0
), page as (
  select brand_id, last_day, full_prev, console.url_slug(regexp_replace(dim_value, '[?#].*$', '')) as page_slug,
         coalesce(sum(ai_clicks), 0) as ai_clicks, coalesce(sum(ai_impressions), 0) as ai_impressions, coalesce(sum(all_clicks), 0) as all_clicks,
         coalesce(sum(ai_clicks_prev), 0) as ai_clicks_prev, coalesce(sum(ai_impressions_prev), 0) as ai_impressions_prev
    from url
   group by 1, 2, 3, 4
)
select g.brand_id as brand_slug, g.page_slug, p.page_name, p.fingerprint as page_fp, p.page_language,
       g.ai_impressions, g.ai_clicks, round(g.ai_clicks::numeric / g.ai_impressions, 4) as ai_ctr,
       g.all_clicks, round(g.ai_clicks::numeric / nullif(g.all_clicks, 0), 4) as ai_share,
       g.all_clicks >= 20 as share_reliable,                               -- same floor as public.v_gsc_ai_page_share
       case when g.full_prev then g.ai_impressions_prev end as ai_impressions_prev,
       case when g.full_prev then g.ai_clicks_prev end      as ai_clicks_prev,
       g.last_day
  from page g
  left join public.seo_website_page_master p on p.brand_id = g.brand_id and coalesce(nullif(p.slug, ''), 'home') = g.page_slug
 where g.ai_impressions > 0;

revoke all on console_api.ai_google_weekly, console_api.ai_google_pages from public, anon;
grant select on console_api.ai_google_weekly, console_api.ai_google_pages to authenticated;

notify pgrst, 'reload schema';
commit;
