-- Deezy: approved medical review records for the 228 Live pages that had none (TV-039)
-- Basis: the operator confirmed on 2026-12-23 that a doctor reviewed all 228 pages (150 Thai, 78 translations).
-- Same rule as DZ-DR-048b (2026-08-13: a Live Deezy page counts as reviewed by Dr. Oil, dated to the page's own date)
-- and the same method as VTH's 2026-11-30 backfill:
--   67 pages still 'pending'  -> approved (68 rows: one page has a known duplicate row from the 2026-07-06 load)
--   161 pages with no row     -> new approved row
-- Reviewer: auth_189B3FCADE784FBD, the only medical reviewer on every existing Deezy review.
-- approved_at = the day the page went live (published_date). next_review_due follows the page's review_cycle.
-- Stops without changing anything if the list is no longer exactly those 228 pages.
-- Run the whole file in the Supabase SQL editor.
begin;

create temp table gap on commit drop as
select m.page_fingerprint as page_fp, m.published_date as approved_at,
       (m.published_date + case m.review_cycle when 'monthly' then interval '1 month' when 'quarterly' then interval '3 months'
                                               when 'semiannual' then interval '6 months' else interval '1 year' end)::date as due
  from public.v_reviewed_flag_without_record v
  join public.seo_website_page_master m on m.brand_id = v.brand_id and m.page_fingerprint = v.page_fingerprint
 where v.brand_id = 'deezy-dental' and v.status = 'Live';

do $$
begin
  if (select count(*) from gap) <> 228 then raise exception 'expected the 228 confirmed pages, found %', (select count(*) from gap); end if;
  if exists (select 1 from gap where approved_at is null) then raise exception 'a page has no published_date'; end if;
  if exists (select 1 from gap join public.seo_editorial_reviews e using (page_fp) where e.review_type = 'medical' and e.review_status <> 'pending')
    then raise exception 'a page has a medical review someone already decided on'; end if;
end $$;

update public.seo_editorial_reviews e
   set review_status = 'approved', approved = true, approved_at = g.approved_at,
       completed_at = coalesce(e.completed_at, g.approved_at), next_review_due = coalesce(e.next_review_due, g.due), updated_at = now()
  from gap g
 where e.page_fp = g.page_fp and e.review_type = 'medical' and e.review_status = 'pending';

insert into public.seo_editorial_reviews
       (fingerprint, fingerprint_display_name, page_fp, reviewer_fp, review_type, review_stage, review_status,
        approved, approved_at, completed_at, next_review_due)
select 'edrv_' || x.h, right(x.h, 6) || '::medical', g.page_fp, 'auth_189B3FCADE784FBD', 'medical', 'pre_publication', 'approved',
       true, g.approved_at, g.approved_at, g.due
  from gap g
  cross join lateral (select upper(substr(md5(random()::text || g.page_fp), 1, 16)) as h) x
 where not exists (select 1 from public.seo_editorial_reviews e where e.page_fp = g.page_fp and e.review_type = 'medical');

do $$
declare n int;
begin
  select count(*) into n from public.v_reviewed_flag_without_record where brand_id = 'deezy-dental' and status = 'Live';
  if n <> 0 then raise exception 'still % Live pages without an approved record', n; end if;
end $$;

commit;
