-- P1d · DR-083 · 2026-11-29 · APPLIED 2026-11-29 via Supabase apply_migration, operator-approved
-- 1) v_person_same_as: compare names with whitespace removed. Thai sites differ on the space after an
--    honorific ("ทพ.ดร.อมรพงษ์" vs "ทพ.ดร. อมรพงษ์"); that is the same name, not a mismatch.
-- 2) ทพ.ดร. อมรพงษ์: Royal College of Dental Surgeons of Thailand specialist record (operator supplied;
--    page checked 2026-11-29: OMFS + orthodontics, อนุมัติบัตร). This is the specialist registry, not the
--    Dental Council licence page, so license_registry_url stays empty.

begin;

create or replace view public.v_person_same_as with (security_invoker = true) as
select ar.fingerprint as author_fp, ar.person_iri, ar.entity_home_url,
       array_agg(pp.url order by (pp.profile_type = 'entity_home') desc, pp.profile_type, pp.url)
         filter (where pp.include_in_same_as and (pp.last_http_status is null or pp.last_http_status between 200 and 399)) as same_as,
       count(*) filter (where pp.name_as_displayed is not null
                          and regexp_replace(pp.name_as_displayed, '\s', '', 'g') not in (
                                regexp_replace(coalesce(ar.canonical_names->>'th', ''), '\s', '', 'g'),
                                regexp_replace(coalesce(ar.canonical_names->>'en', ''), '\s', '', 'g'),
                                regexp_replace(coalesce(ar.full_name, ''), '\s', '', 'g'))) as name_mismatches
  from public.seo_authors_reviewers ar
  join public.seo_person_profiles pp on pp.author_id = ar.id
 group by ar.fingerprint, ar.person_iri, ar.entity_home_url, ar.canonical_names, ar.full_name;
revoke all on public.v_person_same_as from anon, authenticated;

insert into public.seo_person_profiles (author_id, profile_type, platform, url, is_owned, include_in_same_as,
                                        name_as_displayed, verified_at, last_checked_at, last_http_status, notes)
select id, 'license_registry', 'rcdst', 'https://www.royalthaident.org/specialist/info/1d53593285c4453', false, true,
       'ทพ.ดร.อมรพงษ์ วชิรมน', now(), now(), 200,
       'Royal College of Dental Surgeons of Thailand specialist record: OMFS + orthodontics (อนุมัติบัตร). Not the Dental Council licence page.'
  from public.seo_authors_reviewers where fingerprint = 'auth_E964C7C14EED40E4'
on conflict (url) do nothing;

commit;
