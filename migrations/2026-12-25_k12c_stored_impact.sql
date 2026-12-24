-- Kameie K12c: store page change impact once a day instead of computing it for every done task
-- Why: console_api.actions and console.generate_alerts() call console.first_impact_after() once per done task, and each call
--   computed all of public.v_page_change_impact again (seconds per call; signed-in users have an 8 s limit).
--   console.mv_page_impact         one row per page x change date, the columns first_impact_after returns
--   console.first_impact_after()   same signature and grants, reads the stored copy
--   console.refresh_gsc_mvs()      also refreshes it (00:30 UTC: after the 23:00 UTC Search Console load, before alerts at 01:00)
-- Does not depend on K12a or K12b; any order works. Nothing is dropped. Run the whole file in the Supabase SQL editor.
begin;
set local lock_timeout = '10s';

create materialized view if not exists console.mv_page_impact as
select page_fp, change_date, status, confidence, d_clicks, pct_clicks, d_pos
  from public.v_page_change_impact;
create unique index if not exists mv_page_impact_uq on console.mv_page_impact (page_fp, change_date);
revoke all on console.mv_page_impact from public, anon, authenticated;

create or replace function console.first_impact_after(p_page_fp text, p_from date)
returns table(change_date date, status text, confidence text, d_clicks bigint, pct_clicks numeric, d_pos numeric)
language plpgsql stable security definer set search_path to ''
as $function$
begin
  if p_page_fp is null or p_from is null then
    return;
  end if;
  return query
    select i.change_date, i.status, i.confidence, i.d_clicks, i.pct_clicks, i.d_pos
      from console.mv_page_impact i
     where i.page_fp = p_page_fp and i.change_date >= p_from
     order by i.change_date
     limit 1;
end $function$;

create or replace function console.refresh_gsc_mvs()
returns void language sql security definer set search_path to ''
as $function$
  refresh materialized view concurrently console.mv_brand_gsc_daily;
  refresh materialized view concurrently console.mv_page_gsc_28d;
  refresh materialized view concurrently console.mv_page_impact;
$function$;

commit;
