-- 2026-12-04_dr088_gsc_ai_performance.sql — DR-088 (AI visibility, Google side) · APPLIED 2026-12 by the operator
-- (Supabase SQL editor, GTGT), verified read-only. v_gsc_ai_page_share is replaced by 2026-12-23_dr088b. Additive: one new table + one view. Re-runnable.
--
-- Source: Search Console "Generative AI features" report (Search). Clicks/impressions/CTR from
-- AI Overviews + AI Mode COMBINED (Google does not split them). Clicks added 2026-12-01, backfilled.
--
-- IMPORTANT — this is a SUBSET of the normal Performance report (search type Web), not extra traffic.
-- Every click here is already inside seo_gsc_query_daily. Never add the two together.
--
-- Why a "slice" table and not a daily page table: on 2026-12-04 the Search Console API does not return
-- this report, so the only source is the UI export, and the UI exports one dimension at a time over
-- the chosen date range (Dates tab = daily property totals; Pages/Countries/Devices tab = one row per
-- value for the whole range). One row = one (period, dimension, value). When the API arrives it writes
-- daily rows with period_start = period_end and source = 'api'; nothing else changes.
--
--   seo_gsc_ai_performance   NEW  one row per brand × search_type × period × dimension × value
--   v_gsc_ai_page_share      NEW  per page and period: AI clicks vs all Web clicks of that page
--                                 (feeds the Tsaheylu "AI-assisted conversions (estimate)" number)
--
-- Access: same as seo_gsc_query_daily — RLS on, no policy → service_role only; Kameie reads through
-- console_api views filtered by console.readable_brands() (K7a pattern).
--
-- Rollback (nothing depends on these objects):
--   DROP VIEW IF EXISTS v_gsc_ai_page_share;
--   DROP TABLE IF EXISTS seo_gsc_ai_performance;

BEGIN;

CREATE TABLE IF NOT EXISTS seo_gsc_ai_performance (
  brand_id      text        NOT NULL,                     -- same values as seo_gsc_query_daily.brand_id
  search_type   text        NOT NULL DEFAULT 'web',       -- 'web' = text-based · 'web_multimodal' = Lens / Circle to Search / image
  period_start  date        NOT NULL,                     -- GSC dates are Pacific Time, same as seo_gsc_query_daily
  period_end    date        NOT NULL,
  dimension     text        NOT NULL,                     -- 'total' | 'page' | 'country' | 'device'
  dim_value     text        NOT NULL DEFAULT '',          -- '' for total · full URL as GSC gives it · country as exported · device lowercase
  clicks        integer     NOT NULL,
  impressions   integer     NOT NULL,
  ctr           numeric GENERATED ALWAYS AS
                  (CASE WHEN impressions > 0 THEN round(clicks::numeric / impressions, 4) END) STORED,
  source        text        NOT NULL DEFAULT 'ui_export', -- 'ui_export' | 'api'
  loaded_at     timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (brand_id, search_type, period_start, period_end, dimension, dim_value),
  CONSTRAINT chk_gsc_ai_period     CHECK (period_end >= period_start),
  CONSTRAINT chk_gsc_ai_search     CHECK (search_type IN ('web', 'web_multimodal')),
  CONSTRAINT chk_gsc_ai_dimension  CHECK (dimension IN ('total', 'page', 'country', 'device')),
  CONSTRAINT chk_gsc_ai_total_blank CHECK ((dimension = 'total') = (dim_value = '')),
  CONSTRAINT chk_gsc_ai_device     CHECK (dimension <> 'device' OR dim_value IN ('desktop', 'mobile', 'tablet')),
  CONSTRAINT chk_gsc_ai_page_url   CHECK (dimension <> 'page' OR dim_value ~ '^https?://'),
  CONSTRAINT chk_gsc_ai_counts     CHECK (clicks >= 0 AND impressions >= 0),
  CONSTRAINT chk_gsc_ai_source     CHECK (source IN ('ui_export', 'api'))
);

COMMENT ON TABLE seo_gsc_ai_performance IS
  'DR-088: Search Console Generative AI features report (AI Overviews + AI Mode combined). SUBSET of the Web '
  'performance data in seo_gsc_query_daily — never add the two. One row per period × dimension × value; '
  'UI export = range rows, API (when available) = daily rows. ALWAYS filter brand_id.';

CREATE INDEX IF NOT EXISTS idx_gsc_ai_brand_dim_period
  ON seo_gsc_ai_performance (brand_id, dimension, period_start, period_end);

ALTER TABLE seo_gsc_ai_performance ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON seo_gsc_ai_performance FROM anon, authenticated;

-- Per page and period: how much of the page's Google Web clicks came from AI features.
-- Join is exact on page_url: both reports give the canonical URL in the same form, and it uses
-- idx_gsc_query_daily_brand_page_date. If shares look wrong for a brand, compare with seo_norm_url().
-- web_* sums come from seo_gsc_query_daily, which misses anonymised rare queries → it is LOW, so
-- ai_click_share can be overstated (and exceed 1 on tiny pages); share_reliable flags that.
CREATE OR REPLACE VIEW v_gsc_ai_page_share AS
WITH ai AS (
  SELECT brand_id, period_start, period_end, dim_value AS page_url,
         sum(clicks)::bigint AS ai_clicks, sum(impressions)::bigint AS ai_impressions
  FROM seo_gsc_ai_performance
  WHERE dimension = 'page'
  GROUP BY brand_id, period_start, period_end, dim_value      -- web + web_multimodal together
)
SELECT ai.brand_id, ai.period_start, ai.period_end, ai.page_url,
       ai.ai_clicks, ai.ai_impressions,
       CASE WHEN ai.ai_impressions > 0 THEN round(ai.ai_clicks::numeric / ai.ai_impressions, 4) END AS ai_ctr,
       w.web_clicks, w.web_impressions,
       CASE WHEN w.web_impressions > 0 THEN round(w.web_clicks::numeric / w.web_impressions, 4) END AS web_ctr,
       CASE WHEN w.web_clicks > 0 THEN round(ai.ai_clicks::numeric / w.web_clicks, 4) END AS ai_click_share,
       (w.web_clicks >= 20 AND ai.ai_clicks <= w.web_clicks) AS share_reliable
FROM ai
CROSS JOIN LATERAL (
  SELECT coalesce(sum(q.clicks), 0)::bigint AS web_clicks, coalesce(sum(q.impressions), 0)::bigint AS web_impressions
  FROM seo_gsc_query_daily q
  WHERE q.brand_id = ai.brand_id
    AND q.page_url = ai.page_url
    AND q.snapshot_date BETWEEN ai.period_start AND ai.period_end
    AND q.search_type = 'web'
) w;

COMMENT ON VIEW v_gsc_ai_page_share IS
  'DR-088: per page × period, AI-feature clicks vs all Google Web clicks. ai_click_share is an ESTIMATE '
  '(denominator misses anonymised queries) — label it so in Kameie. Use share_reliable before using it.';

REVOKE ALL ON v_gsc_ai_page_share FROM anon, authenticated;

COMMIT;

-- Verify after running (read-only):
--   SELECT to_regclass('public.seo_gsc_ai_performance'), to_regclass('public.v_gsc_ai_page_share');
--   SELECT relrowsecurity FROM pg_class WHERE oid = 'public.seo_gsc_ai_performance'::regclass;   -- true
--   SELECT grantee, privilege_type FROM information_schema.role_table_grants
--    WHERE table_name IN ('seo_gsc_ai_performance','v_gsc_ai_page_share') AND grantee IN ('anon','authenticated');  -- 0 rows
