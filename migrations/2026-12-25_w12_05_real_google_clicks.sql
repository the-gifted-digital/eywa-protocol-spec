-- 2026-12-25 · W12_05 (DR-078) + W1a fix · real Google clicks in the page impact and keyword conversion views
--
-- Why: seo_gsc_query_daily has no rows for the rare queries Google hides, so its click sums are far below
-- the real ones and before/after trends can point the wrong way (TV-043).
-- seo_gsc_ai_performance (DR-088) holds every Google web click per page and per brand since 2026-05-18.
--
-- 1. v_page_change_impact: clicks, impressions, CTR and the brand comparison use the real numbers.
--    Position still comes from the query table (nothing else has it). Columns, types and order unchanged.
--    Impressions per page exclude jump links (url#section), which Google counts again for each section.
-- 2. v_tsa_keyword_conversion: conversions are split by share of ALL the page's Google clicks, so keyword
--    numbers go down. Two columns added at the end: page_google_clicks_28d, page_hidden_query_conversions_28d.
--
-- Views only: no table or row changes. Safe to re-run. Run the whole file in the Supabase SQL editor.
begin;

create or replace view public.v_page_change_impact
with (security_invoker = true) as
with ev as (
  select page_fp, change_date, brand_id, fields, event_kind, notes
  from public.v_page_change_events
), lo as (
  select min(ev.change_date) - 28 as d from ev
), src as materialized (
  -- W12_05: clicks and impressions = every Google click (seo_gsc_ai_performance.overall_*, all pages);
  -- position = seo_gsc_query_daily, the only source that has it, weighted by its own impressions (qimpr).
  -- Jump links (url#section) keep their clicks but not their impressions: Google counts the same
  -- appearance again for each section, which would inflate impressions and sink CTR.
  select a.brand_id, a.dim_value as page_url, a.period_start as snapshot_date,
    a.overall_clicks as clicks,
    case when a.dim_value like '%#%' then 0 else a.overall_impressions end as impressions
  from public.seo_gsc_ai_performance a
  where a.brand_id in (select ev.brand_id from ev)
    and a.search_type = 'web' and a.dimension = 'page' and a.period_start = a.period_end
    and a.period_start >= (select lo.d from lo)
), gurl as materialized (  -- W12_04: fence, so seo_norm_url runs once per GSC url, not per joined row
  select d.brand_id, d.page_url, public.seo_norm_url(d.page_url) as nurl
  from (select distinct s.brand_id, s.page_url from src s) d  -- src lists every page the query table has
), page_urls as materialized (  -- W12_05: fence, same reason as gurl
  select pm.fingerprint as page_fp, public.seo_norm_url(pm.canonical_url) as nurl
  from public.seo_website_page_master pm
  where pm.canonical_url is not null and pm.fingerprint in (select ev.page_fp from ev)
  union
  select l.page_fp, public.seo_norm_url(l.old_value #>> '{}')
  from public.seo_page_change_log l
  where l.field in ('url', 'final_url') and jsonb_typeof(l.old_value) = 'string'
  union
  select l.page_fp, public.seo_norm_url(l.new_value #>> '{}')
  from public.seo_page_change_log l
  where l.field in ('url', 'final_url') and jsonb_typeof(l.new_value) = 'string'
), pmap as materialized (
  -- W12_03: resolve each page to its GSC page_url(s) first (a few hundred rows), behind a
  -- MATERIALIZED fence, so the GSC read below is an index lookup on (brand_id, page_url, snapshot_date)
  select distinct u.page_fp, gu.brand_id, gu.page_url
  from (select distinct ev.page_fp, ev.brand_id from ev) e
  join page_urls u on u.page_fp = e.page_fp
  join gurl gu on gu.brand_id = e.brand_id and gu.nurl = u.nurl
), pday as materialized (
  -- one row per url per day per source; page_win sums them (int: those sums stay bigint)
  select g.brand_id, g.page_url, g.snapshot_date,
    0 as clicks, 0 as impressions, sum(g.position * g.impressions) as posw, sum(g.impressions)::int as qimpr
  from (select distinct pmap.brand_id, pmap.page_url from pmap) u
  join public.seo_gsc_query_daily g
    on g.brand_id = u.brand_id and g.page_url = u.page_url and g.search_type = 'web'
   and g.snapshot_date >= (select lo.d from lo)
  group by g.brand_id, g.page_url, g.snapshot_date
  union all
  select s.brand_id, s.page_url, s.snapshot_date, s.clicks, s.impressions, null::numeric, 0
  from (select distinct pmap.brand_id, pmap.page_url from pmap) u
  join src s on s.brand_id = u.brand_id and s.page_url = u.page_url
), page_win as (
  select e.page_fp, e.change_date,
    -- 28-day windows
    sum(g.clicks)                       filter (where g.snapshot_date <  e.change_date)     as clicks_b,
    sum(g.impressions)                  filter (where g.snapshot_date <  e.change_date)     as impr_b,
    sum(g.posw)     filter (where g.snapshot_date <  e.change_date)     as posw_b,
    sum(g.qimpr) filter (where g.snapshot_date <  e.change_date) as qimpr_b,
    sum(g.clicks)                       filter (where g.snapshot_date >= e.change_date + 3) as clicks_a,
    sum(g.impressions)                  filter (where g.snapshot_date >= e.change_date + 3) as impr_a,
    sum(g.posw)     filter (where g.snapshot_date >= e.change_date + 3) as posw_a,
    sum(g.qimpr) filter (where g.snapshot_date >= e.change_date + 3) as qimpr_a,
    -- 14-day windows (subsets of the above)
    sum(g.clicks)                   filter (where g.snapshot_date >= e.change_date - 14 and g.snapshot_date < e.change_date)      as clicks_b14,
    sum(g.impressions)              filter (where g.snapshot_date >= e.change_date - 14 and g.snapshot_date < e.change_date)      as impr_b14,
    sum(g.posw) filter (where g.snapshot_date >= e.change_date - 14 and g.snapshot_date < e.change_date)      as posw_b14,
    sum(g.qimpr) filter (where g.snapshot_date >= e.change_date - 14 and g.snapshot_date < e.change_date) as qimpr_b14,
    sum(g.clicks)                   filter (where g.snapshot_date >= e.change_date + 3  and g.snapshot_date < e.change_date + 17) as clicks_a14,
    sum(g.impressions)              filter (where g.snapshot_date >= e.change_date + 3  and g.snapshot_date < e.change_date + 17) as impr_a14,
    sum(g.posw) filter (where g.snapshot_date >= e.change_date + 3  and g.snapshot_date < e.change_date + 17) as posw_a14,
    sum(g.qimpr) filter (where g.snapshot_date >= e.change_date + 3  and g.snapshot_date < e.change_date + 17) as qimpr_a14
  from ev e
  join pmap pm on pm.page_fp = e.page_fp and pm.brand_id = e.brand_id
  join pday g
    on g.brand_id = pm.brand_id and g.page_url = pm.page_url
   and (   (g.snapshot_date >= e.change_date - 28 and g.snapshot_date < e.change_date)
        or (g.snapshot_date >= e.change_date + 3  and g.snapshot_date < e.change_date + 31))
  group by e.page_fp, e.change_date
), brand_daily as (
  select a.brand_id, a.period_start as snapshot_date, sum(a.overall_clicks) as clicks, sum(a.overall_impressions) as impr
  from public.seo_gsc_ai_performance a
  where a.brand_id in (select ev.brand_id from ev)
    and a.search_type = 'web' and a.dimension = 'total' and a.period_start = a.period_end
    and a.period_start >= (select lo.d from lo)
  group by a.brand_id, a.period_start
), brand_cov as (
  select a.brand_id, min(a.period_start) as min_d, max(a.period_start) as max_d
  from public.seo_gsc_ai_performance a
  where a.brand_id in (select ev.brand_id from ev)
    and a.search_type = 'web' and a.dimension = 'total' and a.period_start = a.period_end
  group by a.brand_id
), brand_win as (
  select e.page_fp, e.change_date,
    sum(b.clicks) filter (where b.snapshot_date <  e.change_date)     as clicks_b,
    sum(b.impr)   filter (where b.snapshot_date <  e.change_date)     as impr_b,
    sum(b.clicks) filter (where b.snapshot_date >= e.change_date + 3) as clicks_a,
    sum(b.impr)   filter (where b.snapshot_date >= e.change_date + 3) as impr_a,
    sum(b.clicks) filter (where b.snapshot_date >= e.change_date - 14 and b.snapshot_date < e.change_date)      as clicks_b14,
    sum(b.impr)   filter (where b.snapshot_date >= e.change_date - 14 and b.snapshot_date < e.change_date)      as impr_b14,
    sum(b.clicks) filter (where b.snapshot_date >= e.change_date + 3  and b.snapshot_date < e.change_date + 17) as clicks_a14,
    sum(b.impr)   filter (where b.snapshot_date >= e.change_date + 3  and b.snapshot_date < e.change_date + 17) as impr_a14
  from ev e
  join brand_daily b
    on b.brand_id = e.brand_id
   and (   (b.snapshot_date >= e.change_date - 28 and b.snapshot_date < e.change_date)
        or (b.snapshot_date >= e.change_date + 3  and b.snapshot_date < e.change_date + 31))
  group by e.page_fp, e.change_date
), m as (
  select e.page_fp, e.change_date, e.brand_id, e.event_kind, e.fields, e.notes,
    coalesce(p.clicks_b, 0) as clicks_b,
    coalesce(p.impr_b, 0)   as impr_b,
    p.clicks_b::numeric / nullif(p.impr_b, 0) as ctr_b,
    p.posw_b / nullif(p.qimpr_b, 0)            as pos_b,
    coalesce(p.clicks_a, 0) as clicks_a,
    coalesce(p.impr_a, 0)   as impr_a,
    p.clicks_a::numeric / nullif(p.impr_a, 0) as ctr_a,
    p.posw_a / nullif(p.qimpr_a, 0)            as pos_a,
    bw.clicks_b / nullif(bw.impr_b, 0) as brand_ctr_b,
    bw.clicks_a / nullif(bw.impr_a, 0) as brand_ctr_a,
    bw.clicks_b as brand_clicks_b,
    bw.clicks_a as brand_clicks_a,
    coalesce(p.clicks_b14, 0) as clicks_b14,
    coalesce(p.impr_b14, 0)   as impr_b14,
    p.clicks_b14::numeric / nullif(p.impr_b14, 0) as ctr_b14,
    p.posw_b14 / nullif(p.qimpr_b14, 0)            as pos_b14,
    coalesce(p.clicks_a14, 0) as clicks_a14,
    coalesce(p.impr_a14, 0)   as impr_a14,
    p.clicks_a14::numeric / nullif(p.impr_a14, 0) as ctr_a14,
    p.posw_a14 / nullif(p.qimpr_a14, 0)            as pos_a14,
    bw.clicks_b14 / nullif(bw.impr_b14, 0) as brand_ctr_b14,
    bw.clicks_a14 / nullif(bw.impr_a14, 0) as brand_ctr_a14,
    c.min_d, c.max_d,
    exists (select 1 from ev o
            where o.page_fp = e.page_fp and o.change_date <> e.change_date
              and abs(o.change_date - e.change_date) <= 31) as has_overlap,
    exists (select 1 from ev o
            where o.page_fp = e.page_fp and o.change_date <> e.change_date
              and abs(o.change_date - e.change_date) <= 17) as has_overlap14
  from ev e
  left join page_win  p  on p.page_fp  = e.page_fp and p.change_date  = e.change_date
  left join brand_win bw on bw.page_fp = e.page_fp and bw.change_date = e.change_date
  left join brand_cov c  on c.brand_id = e.brand_id
)
select
  -- ===== existing columns: names, types and order unchanged =====
  page_fp, change_date, brand_id, event_kind, fields, notes,
  clicks_b, impr_b, ctr_b, pos_b,
  clicks_a, impr_a, ctr_a, pos_a,
  clicks_a - clicks_b as d_clicks,
  ctr_a - ctr_b       as d_ctr,
  pos_a - pos_b       as d_pos,
  ctr_a - ctr_b - (brand_ctr_a - brand_ctr_b) as ctr_delta_vs_brand,
  clicks_a::numeric / nullif(clicks_b, 0) - 1 - (brand_clicks_a / nullif(brand_clicks_b, 0) - 1) as clicks_delta_vs_brand,
  case when max_d >= change_date + 30 then 'ready' else 'pending' end as status,
  case
    when impr_b < 100 or impr_a < 100 or has_overlap or min_d is null or min_d > change_date - 28 then 'low'
    when event_kind = 'url_change' then 'medium'
    else 'high'
  end as confidence,
  -- ===== new: 28-day impressions + relative (%) deltas; fractions, 0.1 = +10% =====
  impr_a - impr_b as d_impr,
  clicks_a::numeric / nullif(clicks_b, 0) - 1 as pct_clicks,
  impr_a::numeric   / nullif(impr_b, 0)   - 1 as pct_impr,
  ctr_a / nullif(ctr_b, 0) - 1                as pct_ctr,
  -- ===== new: 14-day early read =====
  clicks_b14, impr_b14, ctr_b14, pos_b14,
  clicks_a14, impr_a14, ctr_a14, pos_a14,
  clicks_a14 - clicks_b14 as d_clicks14,
  impr_a14 - impr_b14     as d_impr14,
  ctr_a14 - ctr_b14       as d_ctr14,
  pos_a14 - pos_b14       as d_pos14,
  clicks_a14::numeric / nullif(clicks_b14, 0) - 1 as pct_clicks14,
  ctr_a14 / nullif(ctr_b14, 0) - 1               as pct_ctr14,
  ctr_a14 - ctr_b14 - (brand_ctr_a14 - brand_ctr_b14) as ctr_delta_vs_brand14,
  case when max_d >= change_date + 16 then 'ready' else 'pending' end as status14,
  case
    when impr_b14 < 50 or impr_a14 < 50 or has_overlap14 or min_d is null or min_d > change_date - 14 then 'low'
    when event_kind = 'url_change' then 'medium'
    else 'high'
  end as confidence14
from m;

revoke all on public.v_page_change_impact from anon;

create or replace view public.v_tsa_keyword_conversion as
with latest as (
  select distinct on (l.brand, l.fingerprint)
         l.brand, l.fingerprint, l.keyword, l.gsc_clicks, l.gsc_impressions,
         l.gsc_ctr, l.gsc_actual_ranking_url, l.gsc_actual_ranking_url_position,
         l.gsc_last_update
  from seo_x_ads_keywords_x_url_daily_logs l
  where l.gsc_actual_ranking_url is not null
  order by l.brand, l.fingerprint, l.gsc_last_update desc
), conv as (
  select e.brand_id, e.entry_slug,
         count(*) as conversions,
         count(distinct e.ga_session_id) as sessions,
         count(*) filter (where e.channel_type = 'line') as line_clicks,
         count(*) filter (where e.channel_type = 'tel')  as call_clicks
  from v_tsa_bond_enriched e
  where e.created_at >= now() - interval '28 days'
    and e.entry_slug is not null
    and e.entry_channel = 'organic_search'
  group by e.brand_id, e.entry_slug
), gsc as (
  -- GSC clicks per (page, query), same 28-day window
  select q.brand_id, q.page_slug, q.query_norm, sum(q.clicks) as q_clicks
  from seo_gsc_query_daily q
  where q.search_type = 'web'
    and q.snapshot_date >= current_date - 28
  group by q.brand_id, q.page_slug, q.query_norm
), gsc_page as (
  select brand_id, page_slug, sum(q_clicks) as page_clicks
  from gsc group by brand_id, page_slug
), real_page as (
  -- every Google click per page, hidden queries included; same window and slug rule as gsc
  select a.brand_id,
         tsa_page_slug(regexp_replace(regexp_replace(a.dim_value, '[?#].*$', ''), '^https?://[^/]+', '')) as page_slug,
         sum(a.overall_clicks) as clicks
  from seo_gsc_ai_performance a
  where a.search_type = 'web' and a.dimension = 'page' and a.period_start = a.period_end
    and a.period_start >= current_date - 28
  group by 1, 2
), base as (
  select br.brand_slug as brand_id, l.*, km.search_intent,
         tsa_page_slug(regexp_replace(l.gsc_actual_ranking_url, '^https?://[^/]+', '')) as slug
  from latest l
  join brands br on br.brand_name = l.brand
  left join seo_x_ads_keywords_contextual_master km on km.fingerprint = l.fingerprint
)
select b.brand_id,
       b.keyword,
       b.search_intent,
       b.gsc_clicks as clicks_roster,
       b.gsc_impressions as impressions_roster,
       round(b.gsc_ctr::numeric, 4) as ctr,
       round(b.gsc_actual_ranking_url_position, 1) as "position",
       b.gsc_last_update::date as measured_on,
       b.gsc_actual_ranking_url as ranking_url,
       b.slug,
       pm.page_fingerprint,
       pm.page_type,
       pm.cluster_id,
       -- 0 when the page had no organic conversions; null when they exist but cannot be attributed
       case when c.conversions is null then 0 else round(c.conversions * s.share, 2) end as conversions_28d,
       case when c.conversions is null then 0 else round(c.sessions    * s.share, 2) end as sessions_28d,
       case when c.conversions is null then 0 else round(c.line_clicks * s.share, 2) end as line_clicks_28d,
       case when c.conversions is null then 0 else round(c.call_clicks * s.share, 2) end as call_clicks_28d,
       coalesce(g.q_clicks, 0) as gsc_clicks_28d,
       round(s.share, 4) as gsc_click_share_28d,
       coalesce(c.conversions, 0) as page_organic_conversions_28d,
       coalesce(c.line_clicks, 0) as page_organic_line_clicks_28d,
       coalesce(c.call_clicks, 0) as page_organic_call_clicks_28d,
       case when c.conversions is null then 'none'
            when s.share is null then 'unattributed_no_gsc_clicks'
            else 'gsc_click_share_28d' end as attribution_method,
       -- page level, repeated on every keyword of the page: never sum these over keywords
       s.page_clicks as page_google_clicks_28d,
       case when c.conversions is null then 0
            else round(c.conversions * (1 - coalesce(gp.page_clicks, 0) / s.page_clicks), 2) end as page_hidden_query_conversions_28d
from base b
left join seo_website_page_master pm on pm.brand_id = b.brand_id and pm.slug = b.slug
left join conv c on c.brand_id = b.brand_id and c.entry_slug = b.slug
left join gsc g on g.brand_id = b.brand_id and g.page_slug = b.slug
               and g.query_norm = seo_kw_norm(b.keyword)
left join gsc_page gp on gp.brand_id = b.brand_id and gp.page_slug = b.slug
left join real_page rp on rp.brand_id = b.brand_id and rp.page_slug = b.slug
cross join lateral (
  -- share of ALL the page's Google clicks. greatest(): never below what the queries already show.
  -- null when the page had no Google clicks at all: conversions stay unattributed
  select d.page_clicks, coalesce(g.q_clicks, 0)::numeric / d.page_clicks as share
  from (select nullif(greatest(coalesce(rp.clicks, 0), coalesce(gp.page_clicks, 0)), 0)::numeric as page_clicks) d
) s;

comment on view public.v_tsa_keyword_conversion is
  'Keyword-level organic conversions (28d). Page organic conversions (tsa_bond entry_channel=organic_search) apportioned by the keyword''s share of ALL Google clicks on the page (seo_gsc_ai_performance), so conversions from queries Google hides are not credited to visible keywords: see page_hidden_query_conversions_28d. Page totals in page_*: do not sum over keywords.';

revoke all on public.v_tsa_keyword_conversion from anon, authenticated;

commit;

-- verify (read-only):
-- select brand_id, count(*) filter (where status14 = 'ready' and confidence14 <> 'low') usable14, sum(clicks_b + clicks_a) from public.v_page_change_impact group by 1;
-- select count(*) from public.v_tsa_keyword_conversion where gsc_click_share_28d > 1 or page_hidden_query_conversions_28d < 0;   -- 0
