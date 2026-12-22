-- 2026-12-23_dr088b_gsc_ai_overall.sql — DR-088 follow-up · APPLIED 2026-12-23 by the
-- operator (Supabase SQL editor, GTGT), verified read-only. Re-runnable.
--
-- Why: the Search Console API returns generative AI data since 2026-12-09 (scope = generativeAi), so
-- rows are now daily (scripts/gsc-ai/load.mjs), and real data showed the first view was wrong:
--   * its denominator came from seo_gsc_query_daily, which has no anonymised queries. For
--     deezy-dental 2026-11-04..12-01 that is 2,018 clicks against 8,697 in Search Console, and
--     2,530 AI clicks — a "share" above 100%. The true share is 29.1%.
--   * per single day almost no page reaches the 20 clicks share_reliable asks for.
--
--   seo_gsc_ai_performance  + overall_clicks / overall_impressions: ALL clicks of the same slice
--                             (AI included), from the same API. NULL on ui_export rows.
--   v_gsc_ai_page_share     rebuilt: one row per brand × page over the brand's last 28 loaded days,
--                             search type web. web_* columns become overall_*.
--
-- Rollback: DROP VIEW v_gsc_ai_page_share; ALTER TABLE seo_gsc_ai_performance
--             DROP COLUMN overall_clicks, DROP COLUMN overall_impressions;
--           then re-create the view from 2026-12-04_dr088_gsc_ai_performance.sql.

BEGIN;

ALTER TABLE seo_gsc_ai_performance
  ADD COLUMN IF NOT EXISTS overall_clicks      integer CHECK (overall_clicks >= 0),
  ADD COLUMN IF NOT EXISTS overall_impressions integer CHECK (overall_impressions >= 0);

COMMENT ON COLUMN seo_gsc_ai_performance.overall_clicks IS
  'All clicks of the same slice, AI features included (API scope = overall). clicks is a subset of this — never add them.';
COMMENT ON COLUMN seo_gsc_ai_performance.overall_impressions IS
  'All impressions of the same slice, AI features included (API scope = overall).';

DROP VIEW IF EXISTS v_gsc_ai_page_share;             -- column list changes, CREATE OR REPLACE cannot
CREATE VIEW v_gsc_ai_page_share AS
WITH last_day AS (
  SELECT brand_id, max(period_end) AS period_end
  FROM seo_gsc_ai_performance
  WHERE dimension = 'total' AND search_type = 'web' AND source = 'api'
  GROUP BY brand_id
), p AS (
  SELECT a.brand_id, l.period_end - 27 AS period_start, l.period_end, a.dim_value AS page_url,
         sum(a.clicks) AS ai_clicks, sum(a.impressions) AS ai_impressions,
         sum(a.overall_clicks) AS overall_clicks, sum(a.overall_impressions) AS overall_impressions
  FROM last_day l
  JOIN seo_gsc_ai_performance a
    ON a.brand_id = l.brand_id AND a.dimension = 'page' AND a.search_type = 'web' AND a.source = 'api'
   AND a.period_start BETWEEN l.period_end - 27 AND l.period_end
  GROUP BY a.brand_id, l.period_end, a.dim_value
  HAVING sum(a.impressions) > 0                      -- pages that appeared in an AI feature
)
SELECT brand_id, period_start, period_end, page_url,
       ai_clicks, ai_impressions, round(ai_clicks::numeric / ai_impressions, 4) AS ai_ctr,
       overall_clicks, overall_impressions,
       round(overall_clicks::numeric / nullif(overall_impressions, 0), 4) AS overall_ctr,
       round(ai_clicks::numeric / nullif(overall_clicks, 0), 4) AS ai_click_share,
       coalesce(overall_clicks >= 20, false) AS share_reliable
FROM p;

COMMENT ON VIEW v_gsc_ai_page_share IS
  'DR-088: per page over the brand''s last 28 loaded days, clicks from Google AI features vs all Google Web clicks. '
  'ai_click_share is measured; conversions derived from it are an ESTIMATE — label them so. Use only where share_reliable.';

REVOKE ALL ON v_gsc_ai_page_share FROM anon, authenticated;

COMMIT;
