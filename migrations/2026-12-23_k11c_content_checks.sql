-- Kameie K11c: two content checks in Site health
--   review_no_record    page is Live and marked has_medical_review, but has no approved medical row in
--                       seo_editorial_reviews (public.v_reviewed_flag_without_record, TV-039)
--   translation_behind  Live translation whose source page changed later (public.v_translation_freshness, Li'fya L9).
--                       Rows with a missing content date are 'unknown' there and are NOT flagged.
-- Same rules as those two views, read from the tables: the views are security_invoker, so a signed-in
-- member (no table policies) would get 0 rows through them, even inside an owner view.
-- Both are notices in the UI: they do not change the health score, and console.generate_alerts()
-- lists the issues it alerts on by name, so they create no alerts.
-- Reads only; no table or row is changed. Run the whole file in the Supabase SQL editor.
begin;

do $$
declare
  d text := pg_get_viewdef('console.page_health_all'::regclass, true);
  a constant text := 'END], NULL::text) AS issues';
begin
  if position('review_no_record' in d) > 0 then raise exception 'K11c is already applied'; end if;
  if position(a in d) = 0 then raise exception 'issues array not found in console.page_health_all'; end if;
  execute 'create or replace view console.page_health_all as ' || replace(d, a, $x$END,
        CASE
            WHEN status = 'Live' AND (brand_slug, page_code) IN (
                   SELECT m.brand_id, m.page_fingerprint FROM public.seo_website_page_master m
                    WHERE m.has_medical_review AND NOT EXISTS (
                          SELECT 1 FROM public.seo_editorial_reviews e
                           WHERE e.page_fp = m.page_fingerprint AND e.review_type = 'medical' AND e.review_status = 'approved')) THEN 'review_no_record'::text
            ELSE NULL::text
        END,
        CASE
            WHEN status = 'Live' AND (brand_slug, page_code) IN (
                   SELECT m.brand_id, m.page_fingerprint FROM public.seo_website_page_master m
                     JOIN public.seo_website_page_master src ON src.page_fingerprint = m.source_translation_fp AND src.brand_id = m.brand_id
                    WHERE src.content_updated_at > m.content_updated_at) THEN 'translation_behind'::text
            ELSE NULL::text
        END], NULL::text) AS issues$x$);
end $$;

commit;
