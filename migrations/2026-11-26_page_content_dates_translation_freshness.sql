-- 2026-11-26_page_content_dates_translation_freshness.sql — Lì'fya (DR-087) SOP v1.3, L9
-- RUN: operator, Supabase SQL editor. Safe to re-run. Adds two nullable columns and one view; changes no row.
--
-- A page carries three dates, each with one source (operator 2026-10-14 for deezy, 2026-11-26 for all):
--   published_date      first go-live. stamp-live sets it once, never moves it.
--   content_updated_at  last real change to the page's CONTENT (the words). This file backports the
--                       column deezy added in its 113_page_master_content_updated_at.sql (2026-10-14).
--   updated_at          row edited. Moves on any column change — audit only, never a content date.
--
-- content_hash is new: a hash of the page's built <main> text, written by the brand's deploy step
-- (stamp-live). When the hash a deploy computes differs from the stored one, the words changed, so
-- stamp-live sets content_updated_at to that day. Nobody types the date, so it cannot be forgotten.
-- A brand whose deploy step does not hash yet (deezy copies its YAML dateModified) leaves it NULL.
--
-- v_translation_freshness: every translation row next to its source.
--   freshness = 'behind'  source content changed after the translation's last content change
--               'current' translation content date >= source content date
--               'unknown' either date is NULL (the brand does not stamp content dates yet)

alter table public.seo_website_page_master
  add column if not exists content_updated_at date,
  add column if not exists content_hash text;

comment on column public.seo_website_page_master.content_updated_at is
  'Last change to the page''s content (its words), as a date. Written by the brand''s deploy step: from content_hash changes (vth) or from the shipped JSON-LD dateModified (deezy). published_date stays the first go-live; updated_at is the row edit time, not a content date. Lì''fya: a translation is behind when its source''s date is later (v_translation_freshness).';
comment on column public.seo_website_page_master.content_hash is
  'Hash of the built page''s <main> text at the last deploy (brand deploy step). A different hash on the next deploy means the content changed: content_updated_at moves to that day. NULL until the brand''s deploy step writes it.';

create or replace view public.v_translation_freshness with (security_invoker = true) as
select t.brand_id,
       s.page_fingerprint      as source_fp,
       s.canonical_url         as source_url,
       t.page_fingerprint      as translation_fp,
       t.page_language,
       t.status,
       t.translation_status,
       s.content_updated_at    as source_content_updated_at,
       t.content_updated_at    as translation_content_updated_at,
       case when s.content_updated_at is null or t.content_updated_at is null then 'unknown'
            when s.content_updated_at > t.content_updated_at then 'behind'
            else 'current' end as freshness,
       s.content_updated_at - t.content_updated_at as days_behind
from public.seo_website_page_master t
join public.seo_website_page_master s
  on s.page_fingerprint = t.source_translation_fp and s.brand_id = t.brand_id
where t.source_translation_fp is not null;

comment on view public.v_translation_freshness is
  'Lì''fya (DR-087) L9: each translation row against its source by content_updated_at. freshness behind = the source''s words changed after the translation''s last change.';

-- Check (expect: two rows for the columns, then the view's counts per brand)
select column_name, data_type from information_schema.columns
where table_schema = 'public' and table_name = 'seo_website_page_master'
  and column_name in ('content_updated_at', 'content_hash');
select brand_id, freshness, count(*) from public.v_translation_freshness group by 1, 2 order by 1, 2;
