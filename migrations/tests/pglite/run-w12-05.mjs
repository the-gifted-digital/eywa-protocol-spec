// Local validation for 2026-12-25_w12_05_real_google_clicks.sql in PGlite.
// 1. The DR-078 self-tests still pass when both GSC tables agree (a trigger mirrors the test rows).
// 2. When Google hides queries, clicks/impressions/CTR come from the real totals and position from the queries.
// 3. Keyword conversions are split by share of all Google clicks, the rest is reported as hidden.
// Usage: npm install && node run-w12-05.mjs
import { PGlite } from '@electric-sql/pglite';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const read = (p) => readFileSync(fileURLToPath(new URL(p, import.meta.url)), 'utf8');
const M = '../../';
const STUBS = `
create role anon; create role authenticated; create role service_role;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
create table seo_website_page_master (
  id uuid primary key default gen_random_uuid(),
  fingerprint text unique not null default ('page_' || substr(md5(random()::text), 1, 16)),
  page_fingerprint text not null unique, fingerprint_display_name text not null,
  brand_id text, status text, canonical_url text, slug text, page_type text, cluster_id text
);
create function tsa_page_slug(path text) returns text language sql immutable as $$
  select coalesce(nullif(regexp_replace(trim(both '/' from split_part(path, '?', 1)), '^(en|zh-cn)(/|$)', ''), ''), 'home') $$;
create function seo_kw_norm(t text) returns text language sql immutable as $$ select lower(trim(t)) $$;
create table seo_gsc_query_daily (
  brand_id text not null, snapshot_date date not null, search_type text, query text not null, page_url text not null,
  page_slug text generated always as (tsa_page_slug(regexp_replace(page_url, '^https?://[^/]+', ''))) stored,
  clicks int, impressions int, ctr numeric, position numeric, loaded_at timestamptz default now(),
  query_norm text generated always as (seo_kw_norm(query)) stored
);
create table brands (brand_slug text, brand_name text);
create table seo_x_ads_keywords_contextual_master (fingerprint text, search_intent text);
create table seo_x_ads_keywords_x_url_daily_logs (brand text, fingerprint text, keyword text, gsc_clicks bigint, gsc_impressions bigint,
  gsc_ctr float8, gsc_actual_ranking_url text, gsc_actual_ranking_url_position numeric, gsc_last_update timestamptz);
create table v_tsa_bond_enriched (brand_id text, entry_slug text, ga_session_id text, channel_type text, entry_channel text, created_at timestamptz);`;

const db = new PGlite();
const notices = [];
let failed = false;
const step = async (name, fn) => {
  try { await fn(); console.log(`ok   ${name}`); }
  catch (e) { failed = true; console.log(`FAIL ${name}: ${e.message}`); }
};
const one = async (sql) => (await db.query(sql)).rows[0];
const eq = (got, want) => {
  for (const [k, v] of Object.entries(want))
    if ((got[k] === null ? null : typeof v === 'number' ? Number(got[k]) : got[k]) !== v) throw new Error(`${k} = ${got[k]}, want ${v}`);
};
const columns = async (v) => (await db.query(`select attname || ' ' || format_type(atttypid, atttypmod) c from pg_attribute
  where attrelid = '${v}'::regclass and attnum > 0 order by attnum`)).rows.map((r) => r.c);

let impactCols, kwCols;
await step('stubs + earlier migrations', async () => {
  await db.exec(STUBS);
  for (const f of ['2026-10-21_eywa_w12_01_dr078_page_change_history', '2026-10-23_eywa_w12_02_dr078_impact_14_28',
    '2026-11-07_eywa_w12_03_dr078_impact_perf', '2026-11-07_eywa_w12_04_dr078_impact_perf2',
    '2026-12-04_dr088_gsc_ai_performance', '2026-12-23_dr088b_gsc_ai_overall',
    '2026-10-21_w1a_v_tsa_keyword_conversion_organic_apportioned']) await db.exec(read(`${M}${f}.sql`));
  impactCols = await columns('v_page_change_impact');
  kwCols = await columns('v_tsa_keyword_conversion');
});
const SQL = read(`${M}2026-12-25_w12_05_real_google_clicks.sql`);
await step('migration (1st run)', () => db.exec(SQL));
await step('migration (2nd run, idempotent)', () => db.exec(SQL));
await step('existing columns keep name, type and order', async () => {
  const a = await columns('v_page_change_impact'), b = await columns('v_tsa_keyword_conversion');
  if (a.join() !== impactCols.join()) throw new Error('v_page_change_impact changed');
  if (b.slice(0, kwCols.length).join() !== kwCols.join() || b.length !== kwCols.length + 2) throw new Error('v_tsa_keyword_conversion changed');
});

await step('mirror trigger', () => db.exec(`
create function mirror() returns trigger language plpgsql as $$ begin
  insert into seo_gsc_ai_performance (brand_id, search_type, period_start, period_end, dimension, dim_value, clicks, impressions, overall_clicks, overall_impressions)
  select new.brand_id, new.search_type, new.snapshot_date, new.snapshot_date, d, v, 0, 0, new.clicks, new.impressions
    from (values ('page', new.page_url), ('total', '')) x(d, v)
  on conflict (brand_id, search_type, period_start, period_end, dimension, dim_value) do update
    set overall_clicks = seo_gsc_ai_performance.overall_clicks + excluded.overall_clicks,
        overall_impressions = seo_gsc_ai_performance.overall_impressions + excluded.overall_impressions;
  return new; end $$;
create trigger mirror after insert on seo_gsc_query_daily for each row when (new.search_type = 'web') execute function mirror();`));
for (const f of ['2026-10-21_w12_01_page_change_history', '2026-10-23_w12_02_impact_14_28']) {
  await step(`${f} self-test when both sources agree`, async () => {
    notices.length = 0;
    try { await db.exec(read(`../${f}.test.sql`), { onNotice: (n) => notices.push(n.message) }); }
    catch (e) { await db.exec('rollback'); throw e; }
    if (!notices.includes('ALL PASS')) throw new Error(JSON.stringify(notices));
  });
}
await db.exec('drop trigger if exists mirror on seo_gsc_query_daily');

await step('impact: real clicks, no jump-link impressions, query position', async () => {
  await db.exec(`
insert into seo_website_page_master (fingerprint, page_fingerprint, fingerprint_display_name, brand_id, status, canonical_url, slug)
  values ('page_x', 'x', 'x', 'b1', 'Live', 'https://b1.test/x', 'x'), ('page_y', 'y', 'y', 'b1', 'Live', 'https://b1.test/y', 'y');
insert into seo_page_change_log (page_fp, brand_id, field, old_value, new_value, detected_at, run_id)
  values ('page_x', 'b1', 'title', '"a"', '"b"', '2026-08-01 03:00+07', 't'), ('page_y', 'b1', 'title', '"a"', '"b"', '2026-08-01 03:00+07', 't');
-- x: visible clicks halve (2 -> 1 a day), real clicks double (5 -> 10); y never shows in the query table
insert into seo_gsc_query_daily (brand_id, snapshot_date, search_type, query, page_url, clicks, impressions, position)
  select 'b1', d::date, 'web', 'q', 'https://b1.test/x', case when d < '2026-08-01' then 2 else 1 end, 10, case when d < '2026-08-01' then 8 else 4 end
  from generate_series(date '2026-07-01', date '2026-09-05', interval '1 day') d;
insert into seo_gsc_ai_performance (brand_id, search_type, period_start, period_end, dimension, dim_value, clicks, impressions, overall_clicks, overall_impressions)
  select 'b1', 'web', d::date, d::date, x.dim, x.v, 0, 0, x.c * case when d < '2026-08-01' then 1 else 2 end, x.i
  from generate_series(date '2026-07-01', date '2026-09-05', interval '1 day') d,
       (values ('page', 'https://b1.test/x', 4, 100), ('page', 'https://b1.test/x#faq', 1, 100), ('page', 'https://b1.test/y', 3, 50), ('total', '', 8, 150)) x(dim, v, c, i);`);
  eq(await one(`select * from v_page_change_impact where page_fp = 'page_x'`), {
    clicks_b: 140, clicks_a: 280, impr_b: 2800, impr_a: 2800, ctr_b: 0.05, pos_b: 8, pos_a: 4, pct_clicks: 1,
    clicks_b14: 70, clicks_a14: 140, pos_b14: 8, pos_a14: 4, clicks_delta_vs_brand: 0, status: 'ready', confidence: 'high' });
  eq(await one(`select * from v_page_change_impact where page_fp = 'page_y'`), { clicks_b: 84, clicks_a: 168, pos_b: null, confidence: 'high' });
});

await step('keyword conversions: share of all clicks, hidden part reported', async () => {
  await db.exec(`
insert into brands values ('b2', 'B2');
insert into seo_x_ads_keywords_x_url_daily_logs values
  ('B2','k1','kw one',1,1,0.1,'https://b2.test/p',3,now()), ('B2','k2','kw two',1,1,0.1,'https://b2.test/p',3,now()),
  ('B2','k3','kw three',1,1,0.1,'https://b2.test/none',3,now()), ('B2','k4','kw four',1,1,0.1,'https://b2.test/hid',3,now());
insert into v_tsa_bond_enriched select 'b2', s, 's' || i, 'line', 'organic_search', now() - interval '2 days' from generate_series(1, 10) i, unnest(array['p','none','hid']) s;
insert into seo_gsc_query_daily (brand_id, snapshot_date, search_type, query, page_url, clicks, impressions, position)
  values ('b2', current_date - 5, 'web', 'kw one', 'https://b2.test/p', 3, 10, 1), ('b2', current_date - 5, 'web', 'kw two', 'https://b2.test/p', 1, 10, 1);
insert into seo_gsc_ai_performance (brand_id, search_type, period_start, period_end, dimension, dim_value, clicks, impressions, overall_clicks, overall_impressions)
  values ('b2','web',current_date-5,current_date-5,'page','https://b2.test/p',0,0,15,100), ('b2','web',current_date-5,current_date-5,'page','https://b2.test/p#a',0,0,5,100),
         ('b2','web',current_date-5,current_date-5,'page','https://b2.test/hid',0,0,6,100);`);
  const kw = (k) => one(`select * from v_tsa_keyword_conversion where keyword = '${k}'`);
  eq(await kw('kw one'), { conversions_28d: 1.5, gsc_click_share_28d: 0.15, page_google_clicks_28d: 20, page_hidden_query_conversions_28d: 8 });
  eq(await kw('kw two'), { conversions_28d: 0.5 });
  eq(await kw('kw three'), { conversions_28d: null, page_hidden_query_conversions_28d: null, attribution_method: 'unattributed_no_gsc_clicks' });
  eq(await kw('kw four'), { conversions_28d: 0, page_hidden_query_conversions_28d: 10 });
});
await step('closed to the API roles', async () => {
  for (const [v, r] of [['v_page_change_impact', 'anon'], ['v_tsa_keyword_conversion', 'anon'], ['v_tsa_keyword_conversion', 'authenticated']])
    if ((await one(`select has_table_privilege('${r}', '${v}', 'select') p`)).p) throw new Error(`${r} can read ${v}`);
});

console.log(failed ? 'RESULT: FAIL' : 'RESULT: PASS');
process.exit(failed ? 1 : 0);
