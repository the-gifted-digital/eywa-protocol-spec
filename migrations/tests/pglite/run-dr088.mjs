// Local validation for 2026-12-04_dr088_gsc_ai_performance.sql + 2026-12-23_dr088b_gsc_ai_overall.sql in PGlite.
// Applies the migration twice (idempotency), then checks constraints, the generated ctr,
// the page-share view and the revokes. Usage: npm install && node run-dr088.mjs
import { PGlite } from '@electric-sql/pglite';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const MIGRATION = fileURLToPath(new URL('../../2026-12-04_dr088_gsc_ai_performance.sql', import.meta.url));
const MIGRATION_B = fileURLToPath(new URL('../../2026-12-23_dr088b_gsc_ai_overall.sql', import.meta.url));
const STUBS = `
create role anon; create role authenticated; create role service_role;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
create table seo_gsc_query_daily (
  brand_id text not null, snapshot_date date not null, search_type text, query text not null, page_url text not null,
  page_slug text, clicks int, impressions int, ctr numeric, position numeric,
  loaded_at timestamptz default now(), query_norm text
);`;

const db = new PGlite();
let failed = false;
const step = async (name, fn) => {
  try { await fn(); console.log(`ok   ${name}`); }
  catch (e) { failed = true; console.log(`FAIL ${name}: ${e.message}`); }
};
const rejects = async (sql) => {
  try { await db.exec(sql); } catch { return; }
  throw new Error(`accepted: ${sql}`);
};
const ins = (vals) => `insert into seo_gsc_ai_performance
  (brand_id, search_type, period_start, period_end, dimension, dim_value, clicks, impressions) values ${vals}`;

await step('stubs', () => db.exec(STUBS));
await step('migration (1st run)', () => db.exec(readFileSync(MIGRATION, 'utf8')));
await step('migration (2nd run, idempotent)', () => db.exec(readFileSync(MIGRATION, 'utf8')));

await step('valid rows + generated ctr', async () => {
  await db.exec(ins(`
    ('b1','web','2026-11-04','2026-11-04','total','',4,250),
    ('b1','web','2026-11-04','2026-12-01','page','https://b1.test/a',30,3000),
    ('b1','web_multimodal','2026-11-04','2026-12-01','page','https://b1.test/a',2,100),
    ('b1','web','2026-11-04','2026-12-01','page','https://b1.test/b',5,500),
    ('b1','web','2026-11-04','2026-12-01','device','mobile',20,2000),
    ('b1','web','2026-11-04','2026-12-01','country','Thailand',30,3000)`));
  const { rows } = await db.query(`select ctr from seo_gsc_ai_performance where dimension='total'`);
  if (Number(rows[0].ctr) !== 0.016) throw new Error(`ctr ${rows[0].ctr}`);
});

await step('constraints reject bad rows', async () => {
  await rejects(ins(`('b1','web','2026-11-05','2026-11-04','total','',1,1)`));            // period backwards
  await rejects(ins(`('b1','news','2026-11-05','2026-11-05','total','',1,1)`));           // search type
  await rejects(ins(`('b1','web','2026-11-05','2026-11-05','query','x',1,1)`));           // dimension
  await rejects(ins(`('b1','web','2026-11-05','2026-11-05','total','x',1,1)`));           // total with value
  await rejects(ins(`('b1','web','2026-11-05','2026-11-05','page','',1,1)`));             // page without value
  await rejects(ins(`('b1','web','2026-11-05','2026-11-05','device','Mobile',1,1)`));     // device case
  await rejects(ins(`('b1','web','2026-11-05','2026-11-05','page','/a',1,1)`));           // page not a URL
  await rejects(ins(`('b1','web','2026-11-05','2026-11-05','total','',-1,1)`));           // negative
  await rejects(ins(`('b1','web','2026-11-04','2026-11-04','total','',9,9)`));            // duplicate key
});

await step('page share view', async () => {
  // page a: 2 web clicks/day × 28 days = 56 inside range, plus rows outside range and other brand/page
  await db.exec(`
    insert into seo_gsc_query_daily (brand_id, snapshot_date, search_type, query, page_url, clicks, impressions)
    select 'b1', d::date, 'web', 'q', 'https://b1.test/a', 2, 100
    from generate_series(date '2026-11-04', date '2026-12-01', interval '1 day') d;
    insert into seo_gsc_query_daily (brand_id, snapshot_date, search_type, query, page_url, clicks, impressions) values
      ('b1','2026-11-03','web','q','https://b1.test/a',100,100),
      ('b2','2026-11-10','web','q','https://b1.test/a',100,100),
      ('b1','2026-11-10','web','q','https://b1.test/b',3,50);`);
  const { rows } = await db.query(`select * from v_gsc_ai_page_share where brand_id='b1' order by page_url`);
  if (rows.length !== 2) throw new Error(`rows ${rows.length}`);
  const [a, b] = rows;
  // a: ai = 30 + 2 (multimodal summed) = 32 clicks / 3100 impr; web = 56 / 2800
  if (Number(a.ai_clicks) !== 32 || Number(a.web_clicks) !== 56 || Number(a.ai_click_share) !== 0.5714 || a.share_reliable !== true)
    throw new Error(`a ${JSON.stringify(a)}`);
  // b: ai 5 > web 3 → share > 1, flagged unreliable
  if (Number(b.web_clicks) !== 3 || b.share_reliable !== false) throw new Error(`b ${JSON.stringify(b)}`);
});

await step('b: migration (1st run)', () => db.exec(readFileSync(MIGRATION_B, 'utf8')));
await step('b: migration (2nd run, idempotent)', () => db.exec(readFileSync(MIGRATION_B, 'utf8')));
await step('b: page share view, last 28 loaded days', async () => {
  const day = (brand, type, from, to, dim, value, c, i, oc, oi, source = 'api') => `insert into seo_gsc_ai_performance
    (brand_id, search_type, period_start, period_end, dimension, dim_value, clicks, impressions, overall_clicks, overall_impressions, source)
    select '${brand}','${type}',d::date,d::date,'${dim}','${value}',${c},${i},${oc},${oi},'${source}'
    from generate_series(date '${from}', date '${to}', interval '1 day') d;`;
  await db.exec(
    day('b3', 'web', '2026-11-01', '2026-12-10', 'total', '', 9, 90, 20, 200) +
    day('b3', 'web', '2026-11-01', '2026-12-10', 'page', 'https://b3.test/a', 1, 10, 4, 40) +        // 28 of 40 days count
    day('b3', 'web', '2026-12-01', '2026-12-02', 'page', 'https://b3.test/small', 1, 10, 2, 20) +    // 4 clicks: not reliable
    day('b3', 'web', '2026-12-01', '2026-12-10', 'page', 'https://b3.test/noai', 0, 0, 5, 50) +      // never in AI: no row
    day('b3', 'web_multimodal', '2026-12-01', '2026-12-10', 'page', 'https://b3.test/a', 7, 70, 7, 70) + // other search type
    day('b3', 'web', '2026-12-01', '2026-12-01', 'page', 'https://b3.test/ui', 9, 90, 'null', 'null', 'ui_export'));
  const { rows } = await db.query(`select *, period_start::text ps, period_end::text pe from v_gsc_ai_page_share where brand_id='b3' order by page_url`);
  const got = rows.map((r) => [r.page_url.slice('https://b3.test'.length), r.ps, r.pe, +r.ai_clicks, +r.overall_clicks, +r.ai_click_share, r.share_reliable]);
  const want = [['/a', '2026-11-13', '2026-12-10', 28, 112, 0.25, true], ['/small', '2026-11-13', '2026-12-10', 2, 4, 0.5, false]];
  if (JSON.stringify(got) !== JSON.stringify(want)) throw new Error(JSON.stringify(got));
});

await step('anon/authenticated revoked', async () => {
  const { rows } = await db.query(`select count(*)::int n from information_schema.role_table_grants
    where table_name in ('seo_gsc_ai_performance','v_gsc_ai_page_share') and grantee in ('anon','authenticated')`);
  if (rows[0].n !== 0) throw new Error(`${rows[0].n} grants left`);
});

console.log(failed ? 'RESULT: FAIL' : 'RESULT: PASS');
process.exit(failed ? 1 : 0);
