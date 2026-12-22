// load.mjs — Search Console generative AI data (AI Overviews + AI Mode) into
// seo_gsc_ai_performance (DR-088). Uses the Search Analytics API with scope=generativeAi
// (available since 2026-12-09, data from 2026-05-18). No npm dependencies.
//
//   node scripts/gsc-ai/load.mjs --brand deezy-dental --dry-run     # fetch + print, writes nothing
//   node scripts/gsc-ai/load.mjs --brand deezy-dental               # last 10 loadable days
//   node scripts/gsc-ai/load.mjs --all --from 2026-05-18            # backfill every brand
//
// Google key:   GSC_KEY or GOOGLE_APPLICATION_CREDENTIALS, else ~/.config/google-mcp/google-mcp-sa.json
// Supabase key: SUPABASE_SERVICE_KEY, else EYWA_SECRETS_ENV=<file holding SUPABASE_SERVICE_KEY=...>
// Brand and property come from brands.brand_slug / gsc_property_url, same as the daily DR-076 flow.
// Idempotent: rows upsert on the table's primary key.

import { existsSync, readFileSync } from 'node:fs';
import { createSign } from 'node:crypto';
import { homedir } from 'node:os';
import { pathToFileURL } from 'node:url';

export const FIRST_DAY = '2026-05-18';            // Google has no generative AI data before this
const PAGE_SIZE = 25000;
const SUPABASE_URL = process.env.SUPABASE_URL ?? 'https://lffcbeszjqzioobqfdav.supabase.co';
const SEARCH_TYPES = { web: 'web', web_multimodal: 'webMultimodal' };      // ours → API
const DIMENSIONS = ['total', 'page', 'country', 'device'];

export const addDays = (d, n) => new Date(Date.parse(`${d}T00:00:00Z`) + n * 86400000).toISOString().slice(0, 10);

export function parseArgs(argv, today = new Date().toISOString().slice(0, 10)) {
  const o = { brands: [], all: false, dryRun: false, from: null, to: null };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--all') o.all = true;
    else if (a === '--dry-run') o.dryRun = true;
    else if (['--brand', '--from', '--to'].includes(a)) {
      const v = argv[++i];
      if (!v || v.startsWith('--')) throw new Error(`${a} needs a value`);
      if (a === '--brand') o.brands.push(v); else o[a.slice(2)] = v;
    } else throw new Error(`unknown argument ${a}`);
  }
  if (o.all === (o.brands.length > 0)) throw new Error('give --brand <slug> (repeatable) or --all');
  o.to ??= addDays(today, -3);                    // GSC final data lags about 3 days
  o.from ??= addDays(o.to, -9);
  for (const d of [o.from, o.to]) {
    if (!/^\d{4}-\d\d-\d\d$/.test(d) || Number.isNaN(Date.parse(d)) || addDays(d, 0) !== d) throw new Error(`bad date ${d}`);
  }
  if (o.from < FIRST_DAY) o.from = FIRST_DAY;
  if (o.from > o.to) throw new Error(`empty range ${o.from}..${o.to}`);
  return o;
}

// AI numbers next to the overall numbers of the same slice (AI is a subset of overall). Slices with
// traffic but no AI impressions become rows with clicks = impressions = 0, so sums over days are right.
// The overall side comes from the API and not from seo_gsc_query_daily: that table misses every
// anonymised query (deezy-dental 2026-11-04..12-01: 2,018 clicks there, 8,697 in Search Console).
export function toRows(ai, overall, { brand, searchType, dimension }) {
  const loaded_at = new Date().toISOString();
  const byKey = new Map(overall.map((r) => [r.keys.join('\n'), { keys: r.keys, overall: r }]));
  for (const r of ai) {
    const k = r.keys.join('\n');
    byKey.set(k, { ...byKey.get(k), keys: r.keys, ai: r });
  }
  return [...byKey.values()].map(({ keys: [date, value = ''], ai: a, overall: w }) => ({
    brand_id: brand, search_type: searchType, period_start: date, period_end: date, dimension,
    dim_value: dimension === 'device' ? value.toLowerCase() : value,
    clicks: a?.clicks ?? 0, impressions: a?.impressions ?? 0,
    overall_clicks: w?.clicks ?? null, overall_impressions: w?.impressions ?? null,
    source: 'api', loaded_at,
  }));
}

export async function fetchAll(query, body) {
  const rows = [];
  for (let startRow = 0; ; startRow += PAGE_SIZE) {
    const page = await query({ ...body, rowLimit: PAGE_SIZE, startRow });
    rows.push(...page);
    if (page.length < PAGE_SIZE) return rows;
  }
}

function googleClient() {
  const path = process.env.GSC_KEY ?? process.env.GOOGLE_APPLICATION_CREDENTIALS ?? `${homedir()}/.config/google-mcp/google-mcp-sa.json`;
  const key = JSON.parse(readFileSync(path, 'utf8'));
  let token, tokenAt = 0;
  function accessToken() {                        // caches the promise, so parallel calls share one token
    if (token && Date.now() - tokenAt < 45 * 60000) return token;
    tokenAt = Date.now();
    return (token = newToken());
  }
  async function newToken() {
    const b64 = (x) => Buffer.from(JSON.stringify(x)).toString('base64url');
    const now = Math.floor(Date.now() / 1000);
    const unsigned = `${b64({ alg: 'RS256', typ: 'JWT' })}.${b64({
      iss: key.client_email, scope: 'https://www.googleapis.com/auth/webmasters.readonly',
      aud: 'https://oauth2.googleapis.com/token', iat: now, exp: now + 3600,
    })}`;
    const sig = createSign('RSA-SHA256').update(unsigned).sign(key.private_key, 'base64url');
    const res = await fetch('https://oauth2.googleapis.com/token', {
      method: 'POST',
      body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion: `${unsigned}.${sig}` }),
    });
    if (!res.ok) throw new Error(`google token ${res.status}`);
    return (await res.json()).access_token;
  }
  return (site) => async (body) => {
    for (let attempt = 1; ; attempt++) {
      const res = await fetch(`https://www.googleapis.com/webmasters/v3/sites/${encodeURIComponent(site)}/searchAnalytics/query`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${await accessToken()}`, 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      });
      if (res.ok) return (await res.json()).rows ?? [];
      const text = (await res.text()).slice(0, 300);
      if ((res.status !== 429 && res.status < 500) || attempt === 4) throw new Error(`gsc ${res.status}: ${text}`);
      await new Promise((r) => setTimeout(r, 2000 * 2 ** attempt));
    }
  };
}

function supabaseClient() {
  let key = process.env.SUPABASE_SERVICE_KEY;
  const file = process.env.EYWA_SECRETS_ENV;
  if (!key && file && existsSync(file)) key = readFileSync(file, 'utf8').match(/^SUPABASE_SERVICE_KEY=(.+)$/m)?.[1].trim();
  if (!key) throw new Error('no Supabase key: set SUPABASE_SERVICE_KEY or EYWA_SECRETS_ENV');
  return async (path, init = {}) => {
    const res = await fetch(`${SUPABASE_URL}/rest/v1/${path}`, {
      ...init,
      headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json', ...init.headers },
    });
    if (!res.ok) throw new Error(`supabase ${res.status}: ${(await res.text()).slice(0, 300)}`);
    return init.method === 'POST' ? null : res.json();
  };
}

async function main() {
  const o = parseArgs(process.argv.slice(2));
  const db = supabaseClient();
  const google = googleClient();
  let brands = await db('brands?select=brand_slug,gsc_property_url&gsc_property_url=not.is.null&order=brand_slug');
  if (!o.all) {
    const missing = o.brands.filter((b) => !brands.some((x) => x.brand_slug === b));
    if (missing.length) throw new Error(`no brand with a GSC property: ${missing.join(', ')}`);
    brands = brands.filter((b) => o.brands.includes(b.brand_slug));
  }
  console.log(`${o.dryRun ? 'DRY RUN ' : ''}${o.from}..${o.to}`);
  let failed = 0;
  for (const { brand_slug: brand, gsc_property_url: site } of brands) {
    try {                                         // one brand without access must not stop the others
      const query = google(site);
      const slices = Object.entries(SEARCH_TYPES).flatMap(([searchType, type]) => DIMENSIONS.map((dimension) => ({ searchType, type, dimension })));
      const rows = (await Promise.all(slices.map(async ({ searchType, type, dimension }) => {
        const body = { startDate: o.from, endDate: o.to, type, dimensions: dimension === 'total' ? ['date'] : ['date', dimension] };
        const [ai, overall] = await Promise.all([fetchAll(query, { ...body, scope: 'generativeAi' }), fetchAll(query, body)]);
        return toRows(ai, overall, { brand, searchType, dimension });
      }))).flat();
      if (!o.dryRun) {
        for (let i = 0; i < rows.length; i += 1000) {
          await db('seo_gsc_ai_performance', {
            method: 'POST', headers: { Prefer: 'resolution=merge-duplicates,return=minimal' },
            body: JSON.stringify(rows.slice(i, i + 1000)),
          });
        }
      }
      const sum = (t, k) => rows.filter((r) => r.dimension === 'total' && r.search_type === t).reduce((n, r) => n + r[k], 0);
      const [c, all] = [sum('web', 'clicks'), sum('web', 'overall_clicks')];
      console.log(`${brand}: ${rows.length} rows · web AI ${c} clicks / ${sum('web', 'impressions')} impressions` +
        ` = ${all ? (100 * c / all).toFixed(1) : 0}% of ${all} clicks`);
    } catch (e) { failed++; console.error(`${brand}: FAILED ${e.message}`); }
  }
  if (failed) process.exitCode = 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((e) => { console.error(e.message); process.exit(1); });
}
