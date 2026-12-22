-- K11a · Kameie: 2027 log partition, nightly refresh timeout, false alerts, GA4 freshness · 2026-12-23
-- 1) public.logs_2027: the daily log had partitions for 2025 and 2026 only and no default, so every insert would fail
--    from 2027-01-01 00:00 UTC. Indexes and the trigger come from the parent; RLS on, no policy, like its siblings.
-- 2) eywa-refresh-quality-mvs failed 2026-12-13..19. refresh_keyword_near_pairs() sets statement_timeout = 10min on
--    itself, but Postgres arms the timer when the outer statement starts, so the database default (120 s) applied.
--    The timeout is now set in the cron command, and page priority runs as its own job so one failure can't stop both.
-- 3) console.url_slug decodes percent-encoding. Thai URLs stored as %E0%B8.. never matched their page: 21 false
--    'Live page redirects' + 21 false 'Canonical points elsewhere', and GA4 / conversions / AI visits left unmatched.
-- 4) console.page_health_all: noindex is an issue only when the page plan doesn't ask for it (index_directive).
-- 5) console.generate_alerts: 'changes' alerts close after 14 days. Rest identical to K10a.
-- 6) console_api.data_freshness gains ga4_last_day.
-- Run in the Supabase SQL editor as one transaction.

begin;

-- ── 1. partition
create table public.logs_2027 partition of public.seo_x_ads_keywords_x_url_daily_logs
  for values from ('2027-01-01 00:00:00+00') to ('2028-01-01 00:00:00+00');
alter table public.logs_2027 enable row level security;

-- ── 2. nightly refresh (cron.schedule with an existing name replaces that job)
select cron.schedule('eywa-refresh-quality-mvs', '0 0 * * *',
  $$set statement_timeout = '10min'; select public.refresh_keyword_near_pairs()$$);
select cron.schedule('eywa-refresh-page-priority', '15 0 * * *',
  $$set statement_timeout = '10min'; select public.refresh_page_priority()$$);

-- ── 3. URL decoding
create function console.url_decode(p text) returns text
language plpgsql immutable strict set search_path = '' as $$
begin
  if p !~ '%[0-9A-Fa-f]{2}' then return p; end if;
  return (select convert_from(decode(string_agg(
                   case when m[1] ~ '^%[0-9A-Fa-f]{2}$' then substr(m[1], 2) else encode(convert_to(m[1], 'UTF8'), 'hex') end,
                   '' order by o), 'hex'), 'UTF8')
            from regexp_matches(p, '%[0-9A-Fa-f]{2}|.', 'g') with ordinality t(m, o));
exception when character_not_in_repertoire or untranslatable_character then
  return p;   -- not UTF-8 (cut or broken URL): leave as is
end $$;
revoke all on function console.url_decode(text) from public, anon;
grant execute on function console.url_decode(text) to authenticated, service_role;

create or replace function console.url_slug(p_url text) returns text
language sql immutable strict set search_path = '' as $$
  select coalesce(nullif(regexp_replace(regexp_replace(console.url_decode(p_url), '^https?://[^/]+', ''), '^/+|/+$', '', 'g'), ''), 'home')
$$;

-- ── 4. page health (same columns as K10a)
create or replace view console.page_health_all as
with p as (
  select p.fingerprint as page_fp, p.page_fingerprint as page_code, p.brand_id as brand_slug, p.slug, p.page_name,
         p.page_type, p.status, p.redirect_target, p.index_directive
    from public.seo_website_page_master p
   where p.status = 'Live' or (p.status = 'Merged' and p.redirect_target is not null)
), j as (
  select p.*, (ls.page_fp is not null) as monitored, ls.url, ls.final_url, ls.http_status, ls.title, ls.meta_description,
         ls.h1, ls.canonical, ls.robots, ls.schema_types, ls.last_checked_at, ls.last_ok_at, ls.consecutive_failures,
         rtrim(console.url_decode(coalesce(ls.final_url, ls.url)), '/') as landed,
         rtrim(console.url_decode(ls.url), '/') as asked,
         coalesce(ls.last_checked_at < now() - interval '3 days', false) as stale
    from p left join public.seo_page_live_state ls on ls.page_fp = p.page_fp
)
select page_fp, page_code, brand_slug, slug, page_name, page_type, status, redirect_target, url, final_url, http_status,
       title, char_length(title) as title_len, meta_description, char_length(meta_description) as meta_len, h1, canonical,
       robots, schema_types, last_checked_at, last_ok_at, consecutive_failures,
       array_remove(array[
         case when status = 'Live' and not monitored then 'not_monitored' end,
         case when status = 'Live' and stale then 'stale_check' end,
         case when monitored and http_status is null and not stale then 'unreachable' end,
         case when http_status >= 400 and not stale then 'http_error' end,
         case when status = 'Merged' and (not monitored or stale) then 'redirect_unverified' end,
         case when status = 'Merged' and monitored and not stale and landed = asked then 'redirect_missing' end,
         case when status = 'Merged' and monitored and not stale and landed <> asked
               and console.url_slug(landed) <> console.url_slug(redirect_target) then 'redirect_wrong_target' end,
         case when status = 'Live' and landed <> asked then 'live_redirected' end,
         case when status = 'Live' and monitored and coalesce(trim(title), '') = '' then 'missing_title' end,
         case when status = 'Live' and char_length(title) > 70 then 'title_long' end,
         case when status = 'Live' and monitored and coalesce(trim(meta_description), '') = '' then 'missing_meta' end,
         case when status = 'Live' and char_length(meta_description) > 160 then 'meta_long' end,
         case when status = 'Live' and monitored and coalesce(trim(h1), '') = '' then 'missing_h1' end,
         case when status = 'Live' and canonical is not null and rtrim(console.url_decode(canonical), '/') <> landed then 'canonical_other' end,
         case when status = 'Live' and robots ilike '%noindex%'
               and index_directive is distinct from 'noindex' then 'noindex' end,
         case when status = 'Live' and monitored and coalesce(cardinality(schema_types), 0) = 0 then 'no_schema' end
       ], null) as issues
  from j;

-- ── 5. alerts
create or replace function console.generate_alerts() returns integer
language plpgsql security definer set search_path = '' as $$
declare n integer := 0; k integer;
begin
  -- health: open new critical issues, resolve cleared ones
  with cur as (
    select h.brand_slug, h.page_fp, h.slug, i as issue, 'health:' || h.page_fp || ':' || i as key
      from console.page_health_all h, unnest(h.issues) i
     where i in ('http_error','unreachable','redirect_missing','redirect_wrong_target','noindex','live_redirected')
  ), ins as (
    insert into console.alerts (brand_slug, kind, severity, title, body, link, dedupe_key)
    select c.brand_slug, 'health', 'critical',
           case c.issue when 'http_error' then 'HTTP error' when 'unreachable' then 'Unreachable'
                        when 'redirect_missing' then 'Redirect missing' when 'redirect_wrong_target' then 'Redirect to wrong page'
                        when 'noindex' then 'noindex on a live page' else 'Live page redirects' end || ': /' || coalesce(c.slug, ''),
           null, '/health?brand=' || c.brand_slug || '&issue=' || c.issue, c.key
      from cur c
     where not exists (select 1 from console.alerts a where a.dedupe_key = c.key and a.resolved_at is null)
    returning 1
  ) select count(*) into k from ins; n := n + k;
  update console.alerts a set resolved_at = now()
   where a.kind = 'health' and a.resolved_at is null
     and not exists (select 1 from console.page_health_all h, unnest(h.issues) i
                      where a.dedupe_key = 'health:' || h.page_fp || ':' || i);

  -- drop: clicks 28d <= 60% of previous 28d
  with cur as (
    select g.brand_id as brand_slug, g.page_slug, g.clicks_28d, g.clicks_prev_28d,
           'drop:' || g.brand_id || ':' || g.page_slug as key
      from console.mv_page_gsc_28d g
     where g.clicks_prev_28d >= 20 and g.clicks_28d <= g.clicks_prev_28d * 0.6
  ), ins as (
    insert into console.alerts (brand_slug, kind, severity, title, body, link, dedupe_key)
    select c.brand_slug, 'drop', 'warning', 'Clicks down ' || round(100 - 100.0 * c.clicks_28d / c.clicks_prev_28d) || '%: /' || c.page_slug,
           c.clicks_prev_28d || ' → ' || c.clicks_28d || ' clicks (28 days)', '/brands/' || c.brand_slug, c.key
      from cur c
     where not exists (select 1 from console.alerts a where a.dedupe_key = c.key and a.resolved_at is null)
    returning 1
  ) select count(*) into k from ins; n := n + k;
  update console.alerts a set resolved_at = now()
   where a.kind = 'drop' and a.resolved_at is null
     and not exists (select 1 from console.mv_page_gsc_28d g
                      where a.dedupe_key = 'drop:' || g.brand_id || ':' || g.page_slug
                        and g.clicks_prev_28d >= 20 and g.clicks_28d <= g.clicks_prev_28d * 0.6);

  -- ux: Clarity script errors in >= 20% of a page's sessions (>= 30 sessions, 28 days)
  with cur as (
    select c.brand_slug, c.page_slug, c.sessions_28d, c.script_error_sessions,
           'ux:js:' || c.brand_slug || ':' || c.page_slug as key
      from console.mv_clarity_page_28d c
     where c.device = 'All' and c.sessions_28d >= 30 and c.script_error_sessions >= 0.2 * c.sessions_28d
                        and exists (select 1 from public.v_clarity_page_daily v      -- still erroring in the last 7 days
                                     where v.brand_id = c.brand_slug and v.page_slug = c.page_slug and v.script_error_sessions > 0
                                       and v.snapshot_date > (select max(s.snapshot_date) from public.seo_clarity_daily s where s.brand_id = c.brand_slug) - 7)
  ), ins as (
    insert into console.alerts (brand_slug, kind, severity, title, body, link, dedupe_key)
    select c.brand_slug, 'ux', 'warning',
           'JavaScript errors in ' || round(100.0 * c.script_error_sessions / c.sessions_28d) || '% of sessions: /' || c.page_slug,
           c.script_error_sessions || ' of ' || c.sessions_28d || ' Clarity sessions hit a script error (28 days)',
           '/brands/' || c.brand_slug || '?tab=insights', c.key
      from cur c
     where not exists (select 1 from console.alerts a where a.dedupe_key = c.key and a.resolved_at is null)
    returning 1
  ) select count(*) into k from ins; n := n + k;
  update console.alerts a set resolved_at = now()
   where a.kind = 'ux' and a.resolved_at is null
     and not exists (select 1 from console.mv_clarity_page_28d c
                      where a.dedupe_key = 'ux:js:' || c.brand_slug || ':' || c.page_slug
                        and c.device = 'All' and c.sessions_28d >= 30 and c.script_error_sessions >= 0.2 * c.sessions_28d
                        and exists (select 1 from public.v_clarity_page_daily v      -- still erroring in the last 7 days
                                     where v.brand_id = c.brand_slug and v.page_slug = c.page_slug and v.script_error_sessions > 0
                                       and v.snapshot_date > (select max(s.snapshot_date) from public.seo_clarity_daily s where s.brand_id = c.brand_slug) - 7));

  -- conversion: last 7 full days (Bangkok) <= 50% of the weekly average over the 4 weeks before, average >= 10
  with t as (select (now() at time zone 'Asia/Bangkok')::date as d
  ), w as (
    select e.brand_slug,
           count(*) filter (where e.day >= t.d - 7 and e.day < t.d) as cur7,
           count(*) filter (where e.day >= t.d - 35 and e.day < t.d - 7) / 4.0 as base7
      from console.mv_conv_events e cross join t
     where e.day >= t.d - 35 and e.day < t.d
     group by 1
  ), cur as (
    select w.*, 'conv:' || w.brand_slug as key from w where w.base7 >= 10 and w.cur7 <= w.base7 * 0.5
  ), ins as (
    insert into console.alerts (brand_slug, kind, severity, title, body, link, dedupe_key)
    select c.brand_slug, 'conversion', 'warning', 'Conversions down ' || round(100 - 100.0 * c.cur7 / c.base7) || '% this week',
           c.cur7 || ' conversions in the last 7 days vs ' || round(c.base7) || ' a week on average over the 4 weeks before',
           '/brands/' || c.brand_slug || '?tab=conversions', c.key
      from cur c
     where not exists (select 1 from console.alerts a where a.dedupe_key = c.key and a.resolved_at is null)
    returning 1
  ) select count(*) into k from ins; n := n + k;
  with t as (select (now() at time zone 'Asia/Bangkok')::date as d
  ), w as (
    select e.brand_slug,
           count(*) filter (where e.day >= t.d - 7 and e.day < t.d) as cur7,
           count(*) filter (where e.day >= t.d - 35 and e.day < t.d - 7) / 4.0 as base7
      from console.mv_conv_events e cross join t
     where e.day >= t.d - 35 and e.day < t.d
     group by 1
  )
  update console.alerts a set resolved_at = now()
   where a.kind = 'conversion' and a.resolved_at is null
     and not exists (select 1 from w where a.dedupe_key = 'conv:' || w.brand_slug and w.base7 >= 10 and w.cur7 <= w.base7 * 0.5);

  -- changes: one alert per brand per change day (last 3 days), never re-sent
  with cur as (
    select c.brand_id as brand_slug, c.change_date, count(*) as cnt, count(distinct c.page_fp) as pages,
           'changes:' || c.brand_id || ':' || c.change_date as key
      from public.seo_page_change_log c
     where c.field in ('title','h1','meta_description','http_status') and c.change_date >= current_date - 3
     group by 1, 2
  ), ins as (
    insert into console.alerts (brand_slug, kind, severity, title, body, link, dedupe_key)
    select c.brand_slug, 'changes', 'info', c.pages || case when c.pages = 1 then ' page edited' else ' pages edited' end,
           c.cnt || ' changes (title / H1 / meta / HTTP) on ' || to_char(c.change_date, 'YYYY-MM-DD'),
           '/health?brand=' || c.brand_slug, c.key
      from cur c
     where not exists (select 1 from console.alerts a where a.dedupe_key = c.key)
    returning 1
  ) select count(*) into k from ins; n := n + k;
  update console.alerts a set resolved_at = now()   -- news, not a problem: closes after 14 days (dedupe ignores resolved_at, so never re-sent)
   where a.kind = 'changes' and a.resolved_at is null and a.created_at < now() - interval '14 days';

  -- impact: done tasks whose first change has been measured (not pending), once per task
  with cur as (
    select a.id, a.brand_slug, coalesce(a.title, a.action_key) as title, imp.status, imp.pct_clicks
      from console.actions a
      join public.seo_website_page_master p on p.brand_id = a.brand_slug and p.page_fingerprint = a.page_code
      cross join lateral console.first_impact_after(p.fingerprint, a.done_at::date - 1) imp
     where a.status = 'done' and a.done_at is not null and imp.status is distinct from 'pending'
  ), ins as (
    insert into console.alerts (brand_slug, kind, severity, title, body, link, dedupe_key)
    select c.brand_slug, 'impact', 'info', 'Impact measured: ' || left(c.title, 80),
           'Result: ' || coalesce(c.status, '-') || coalesce(' · clicks ' || round(c.pct_clicks) || '%', ''),
           '/actions', 'impact:' || c.id
      from cur c
     where not exists (select 1 from console.alerts a where a.dedupe_key = 'impact:' || c.id)
    returning 1
  ) select count(*) into k from ins; n := n + k;

  return n;
end $$;

-- ── 6. freshness
create or replace view console_api.data_freshness as
select b.brand_slug,
       (select max(d.snapshot_date) from console.mv_brand_gsc_daily d where d.brand_id = b.brand_slug)     as gsc_last_day,
       (select max(s.last_checked_at) from public.seo_page_live_state s where s.brand_id = b.brand_slug)   as crawl_last_at,
       (select max(c.snapshot_date) from public.seo_clarity_daily c where c.brand_id = b.brand_slug)       as clarity_last_day,
       (select max(g.last_day) from console.mv_page_ga4_28d g where g.brand_slug = b.brand_slug)           as ga4_last_day
  from public.brands b
 where b.brand_slug in (select console.readable_brands());

-- ── apply now instead of waiting for tonight's jobs
select console.refresh_conv_mvs();
select console.refresh_insight_mvs();
select console.generate_alerts();

commit;

-- Verify (read-only):
-- select kind, count(*) from console.alerts where resolved_at is null group by 1;
-- select jobname, schedule, command from cron.job where jobname like 'eywa-refresh%';
-- select brand_slug, ga4_last_day from console_api.data_freshness;   -- signed in as a member
