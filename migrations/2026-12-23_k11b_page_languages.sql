-- K11b · Kameie: restore the task list, match data to the right language page, count translations apart · 2026-12-23
-- 1) console_api.actions is missing since 2026-11-06: a rebuild of public.mv_page_priority used DROP ... CASCADE and the
--    view that read it went with it (Tasks page, open-task counts). Recreated here. It now reads the priority list through
--    console.priority_feed(); a function has no dependency on the matview, so the next rebuild cannot drop the view.
-- 2) Live URLs and plan slugs differ for two kinds of page:
--      translations     /en/about/            → about-en        /de/ → home-de
--      Deezy branches   /locations/bangrak/   → bangrak         /en/locations/bangrak/ → bangrak-en
--    console.plan_slug() turns the first form into the second and console.url_slug() applies it, so GA4, Tsaheylu, AI visits,
--    speed and ranking data reach the right page. GSC clicks used public.tsa_page_slug, which files /en/ and /zh-cn/ under
--    the Thai page; the two GSC page matviews now use console.url_slug as well. tsa_page_slug itself is shared: unchanged.
-- 3) console.page_links_all: live links are matched by the same rule.
-- 4) Translated pages get no 'upgrade citations' / 'merge' tasks: the Thai source page carries that work.
-- 5) New last columns: page_language on plan_pages, page_health, page_inventory; pages_translated on brands, whose
--    pages_total / pages_live now count source pages only.
-- Not covered: Clarity and the query list (mv_query_28d) still use public.tsa_page_slug.
-- Run in the Supabase SQL editor as one transaction.

begin;
set local statement_timeout = '10min';

-- ── URL path → plan slug
-- ponytail: fixed locale list; add a locale here when a brand launches one (a generic [a-z]{2} would eat paths like /lp/…)
create function console.plan_slug(p text) returns text
language sql immutable parallel safe as $$
  select case when p ~ '^(en|zh-cn|ar|de|ja|ko|mn|my|ru)(/|$)'
    then coalesce(nullif(regexp_replace(regexp_replace(p, '^[^/]+/?', ''), '^locations/', ''), ''), 'home') || '-' || split_part(p, '/', 1)
    else regexp_replace(p, '^locations/', '') end
$$;

create or replace function console.url_slug(p_url text) returns text
language sql immutable strict set search_path = '' as $$
  select console.plan_slug(coalesce(nullif(regexp_replace(regexp_replace(console.url_decode(p_url), '^https?://[^/]+', ''), '^/+|/+$', '', 'g'), ''), 'home'))
$$;

do $$
begin
  assert console.url_slug('https://x.com/') = 'home';
  assert console.url_slug('https://x.com/about/') = 'about';
  assert console.url_slug('https://x.com/en') = 'home-en';
  assert console.url_slug('https://x.com/zh-cn/locations/bangrak/') = 'bangrak-zh-cn';
  assert console.url_slug('https://x.com/locations/bangrak/') = 'bangrak';
  assert console.url_slug('https://x.com/locations/') = 'locations';
  assert console.url_slug('/de/team/dr-x/') = 'team/dr-x-de';
  assert console.url_slug('/my-page/') = 'my-page' and console.url_slug('/lp/a/') = 'lp/a';
end $$;

-- ── GSC per page: same columns as before, slug from the URL. Built beside the old ones, readers moved over, then swapped.
create materialized view console.mv_page_gsc_28d_new as
with u as materialized (
  select page_url, console.url_slug(regexp_replace(page_url, '[?#].*$', '')) as page_slug
    from (select distinct page_url from public.seo_gsc_query_daily) d
), bounds as (
  select brand_id, max(snapshot_date) as last_day from public.seo_gsc_query_daily group by brand_id
), agg as (
  select g.brand_id, u.page_slug,
         sum(g.clicks)      filter (where g.snapshot_date > b.last_day - 28) as clicks_28d,
         sum(g.impressions) filter (where g.snapshot_date > b.last_day - 28) as impressions_28d,
         sum(g.position * g.impressions) filter (where g.snapshot_date > b.last_day - 28)
           / nullif(sum(g.impressions) filter (where g.snapshot_date > b.last_day - 28), 0) as position_28d,
         sum(g.clicks)      filter (where g.snapshot_date <= b.last_day - 28) as clicks_prev_28d,
         sum(g.impressions) filter (where g.snapshot_date <= b.last_day - 28) as impressions_prev_28d,
         max(b.last_day) as last_day
    from public.seo_gsc_query_daily g
    join bounds b using (brand_id)
    join u on u.page_url = g.page_url
   where g.search_type = 'web' and g.snapshot_date > b.last_day - 56
   group by g.brand_id, u.page_slug
)
select brand_id, page_slug, coalesce(clicks_28d, 0) as clicks_28d, coalesce(impressions_28d, 0) as impressions_28d,
       round(position_28d, 2) as position_28d, coalesce(clicks_prev_28d, 0) as clicks_prev_28d,
       coalesce(impressions_prev_28d, 0) as impressions_prev_28d, last_day
  from agg;

create materialized view console.mv_page_query_28d_new as
with u as materialized (
  select page_url, console.url_slug(regexp_replace(page_url, '[?#].*$', '')) as page_slug
    from (select distinct page_url from public.seo_gsc_query_daily) d
), last as (
  select brand_id, max(snapshot_date) as d from public.seo_gsc_query_daily group by brand_id
)
select q.brand_id as brand_slug, u.page_slug, q.query_norm, min(q.query) as query,
       sum(q.clicks) as clicks, sum(q.impressions) as impressions,
       round(sum(q.position * q.impressions) / nullif(sum(q.impressions), 0), 1) as position
  from public.seo_gsc_query_daily q
  join last on last.brand_id = q.brand_id
  join u on u.page_url = q.page_url
 where q.search_type = 'web' and q.snapshot_date > last.d - 28 and q.query_norm is not null
 group by q.brand_id, u.page_slug, q.query_norm;

do $$
declare mv text; v regclass;
begin
  foreach mv in array array['mv_page_gsc_28d', 'mv_page_query_28d'] loop
    for v in select distinct r.ev_class::regclass from pg_depend d join pg_rewrite r on r.oid = d.objid
              where d.refobjid = ('console.' || mv)::regclass and r.ev_class <> d.refobjid loop
      execute format('create or replace view %s as %s', v, replace(pg_get_viewdef(v, true), mv, mv || '_new'));
    end loop;
    execute format('drop materialized view console.%I', mv);          -- no cascade: fails if a reader was missed
    execute format('alter materialized view console.%I rename to %I', mv || '_new', mv);
  end loop;
end $$;
create unique index mv_page_gsc_28d_uq on console.mv_page_gsc_28d (brand_id, page_slug);
create unique index mv_page_query_28d_brand_slug_page_slug_query_norm_idx on console.mv_page_query_28d (brand_slug, page_slug, query_norm);
revoke all on console.mv_page_gsc_28d, console.mv_page_query_28d from public, anon, authenticated;

-- ── small edits to live view definitions; stops if the text to change is not there
create function pg_temp.patch_view(v regclass, a text, b text) returns void language plpgsql as $$
declare d text := pg_get_viewdef(v, true);
begin
  if position(a in d) = 0 then raise exception 'text not found in %: %', v, a; end if;
  execute format('create or replace view %s as %s', v, replace(d, a, b));
end $$;

select pg_temp.patch_view('console.page_links_all', 't.slug = ll.to_slug',
  't.slug = case when ll.to_slug ~ ''%'' then console.url_slug(ll.to_slug) else console.plan_slug(ll.to_slug) end');
select pg_temp.patch_view('console.page_links_all', E'll.to_slug,\n',
  E'case when ll.to_slug ~ ''%'' then console.url_slug(ll.to_slug) else console.plan_slug(ll.to_slug) end as to_slug,\n');
select pg_temp.patch_view('console_api.plan_pages', E'pg.sitemap_section\n', E'pg.sitemap_section,\n    pg.page_language\n');
select pg_temp.patch_view('console_api.page_inventory', 'g.last_day AS gsc_last_day', 'g.last_day AS gsc_last_day, p.page_language');

create or replace view console_api.page_health as
select h.*, p.page_language
  from console.page_health_all h
  join public.seo_website_page_master p on p.fingerprint = h.page_fp
 where h.brand_slug in (select console.readable_brands());

create or replace view console_api.brands as
select b.brand_slug, b.brand_name, b.brand_web_url, nullif(trim(b.status), '') as status,
       (select count(*) from public.seo_website_page_master p where p.brand_id = b.brand_slug and p.source_translation_fp is null) as pages_total,
       (select count(*) from public.seo_website_page_master p where p.brand_id = b.brand_slug and p.source_translation_fp is null and p.status = 'Live') as pages_live,
       (select max(d.snapshot_date) from console.mv_brand_gsc_daily d where d.brand_id = b.brand_slug) as gsc_last_day,
       (select count(*) from public.seo_website_page_master p where p.brand_id = b.brand_slug and p.source_translation_fp is not null and p.status = 'Live') as pages_translated
  from public.brands b
 where b.brand_slug in (select console.readable_brands());

-- ── tasks
create function console.priority_feed()
returns table (brand_id text, page_fingerprint text, suggested_action text, score numeric, top_signals text[], refreshed_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select v.brand_id, v.page_fingerprint, v.suggested_action, v.score, v.top_signals, v.refreshed_at
    from public.v_page_priority v
    join public.seo_website_page_master p on p.page_fingerprint = v.page_fingerprint and p.brand_id = v.brand_id
   where v.brand_id in (select console.readable_brands())
     and not (p.source_translation_fp is not null and v.suggested_action ~ '^(upgrade citations|merge)')
$$;
revoke all on function console.priority_feed() from public, anon;
grant execute on function console.priority_feed() to authenticated, service_role;   -- rows are limited to the caller's brands

-- same columns and rules as K10a
create view console_api.actions as
with page as (
  select p.brand_id, p.page_fingerprint as page_code, p.fingerprint as page_fp, p.slug, p.page_name, p.page_type
    from public.seo_website_page_master p
   where p.brand_id in (select console.readable_brands())
), feed as (
  select a.id as action_id, v.brand_id as brand_slug, 'priority'::text as source,
         v.page_fingerprint as page_code, v.suggested_action as title, v.score, v.top_signals, v.refreshed_at,
         a.status, a.assignee, a.note, a.due_date, a.created_at, a.updated_at, a.done_at, a.done_by
    from console.priority_feed() v
    left join console.actions a
      on a.brand_slug = v.brand_id and a.page_code = v.page_fingerprint and a.action_key = v.suggested_action
), linkfeed as (                 -- one task per page with planned links missing on the live page
  -- ponytail: score = 5 per missing link, capped at 50 (feed scores run 0–85); weight by link_priority if it starts to matter
  select a.id as action_id, g.brand_slug, 'priority'::text as source, g.page_code, 'add planned links'::text as title,
         least(50, 5 * g.missing)::numeric as score, array[g.missing || ' planned links missing'] || g.targets as top_signals,
         g.refreshed_at, a.status, a.assignee, a.note, a.due_date, a.created_at, a.updated_at, a.done_at, a.done_by
    from console.mv_link_gaps g
    left join console.actions a
      on a.brand_slug = g.brand_slug and a.page_code = g.page_code and a.action_key = 'add planned links'
   where g.brand_slug in (select console.readable_brands())
), kept as (                     -- manual tasks, and triaged ones whose recommendation has left the feeds
  select a.id as action_id, a.brand_slug, a.source, a.page_code, coalesce(a.title, a.action_key) as title,
         null::numeric as score, null::text[] as top_signals, null::timestamptz as refreshed_at,
         a.status, a.assignee, a.note, a.due_date, a.created_at, a.updated_at, a.done_at, a.done_by
    from console.actions a
   where a.brand_slug in (select console.readable_brands())
     and (a.source = 'manual'
          or not exists (select 1 from feed f where f.action_id = a.id)
         and not exists (select 1 from linkfeed l where l.action_id = a.id))
), allx as (
  select * from feed union all select * from linkfeed union all select * from kept
)
select x.action_id, x.brand_slug, x.source, x.page_code, pg.page_fp, pg.slug, pg.page_name, pg.page_type,
       x.title, x.score, x.top_signals,
       case
         when x.title ilike 'add internal links%' or x.title ilike 'add planned links%' or x.title ilike 'fix landing UX%' then 'webmaster'
         when x.source = 'manual' then null
         else 'seo_specialist'
       end                                         as role_hint,
       coalesce(x.status, 'open')                  as status,
       x.assignee, u.email as assignee_email, x.note, x.due_date, x.created_at, x.updated_at, x.done_at,
       g.clicks_28d, g.clicks_prev_28d, g.impressions_28d, g.position_28d,
       imp.change_date as impact_change_date, imp.status as impact_status, imp.confidence as impact_confidence,
       imp.d_clicks as impact_d_clicks, imp.pct_clicks as impact_pct_clicks, imp.d_pos as impact_d_pos,
       x.refreshed_at as feed_refreshed_at
  from allx x
  left join page pg on pg.brand_id = x.brand_slug and pg.page_code = x.page_code
  left join auth.users u on u.id = x.assignee
  left join console.mv_page_gsc_28d g on g.brand_id = x.brand_slug and g.page_slug = coalesce(nullif(pg.slug, ''), 'home')
  left join lateral console.first_impact_after(pg.page_fp, x.done_at::date - 1) imp(change_date, status, confidence, d_clicks, pct_clicks, d_pos)
    on x.done_at is not null;
revoke all on console_api.actions from public, anon;
grant select on console_api.actions to authenticated;

-- ── fill everything that depends on the new slug rule (the nightly jobs keep it up to date)
refresh materialized view console.mv_page_ga4_28d;
refresh materialized view console.mv_page_tech;
refresh materialized view console.mv_keyword_rank_28d;
refresh materialized view console.mv_ai_visits_page_28d;
refresh materialized view console.mv_ai_visits_daily;
refresh materialized view console.mv_conv_events;
refresh materialized view console.mv_link_gaps;

notify pgrst, 'reload schema';
commit;
