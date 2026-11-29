-- P1c · DR-083 · ทพ.ดร. อมรพงษ์ วชิรมน (auth_E964C7C14EED40E4): roles at all 8 brands + VTH reviewer scope · 2026-11-29
-- Operator rulings 2026-11-29:
--   · he is medical_director at every brand in his brand_scope (vitality-hospital was 'consultant' in P1b → corrected)
--   · at vth-biodent he reviews everything (all clusters, incl. pages with no cluster_id)
--   · dental-council registry link: none that opens his record directly → skipped for now
-- Adds cluster_slug = '*' (whole brand) to seo_reviewer_scope. A row for the exact cluster wins over '*',
-- so a brand-wide 'primary' can still carry a per-cluster 'excluded'.
-- Requires P1a + P1b. APPLIED 2026-11-29 via Supabase apply_migration, operator-approved.

begin;

-- 1 · '*' = whole brand; exact cluster row takes precedence
comment on column public.seo_reviewer_scope.cluster_slug is
  'seo_topic_cluster_master.cluster_slug (soft FK), or ''*'' = every cluster of the brand incl. pages with no cluster_id. An exact-cluster row overrides ''*''.';

create or replace view public.v_review_scope_violations with (security_invoker = true) as
select b.brand_slug, p.cluster_id, p.page_fingerprint, p.slug, e.review_status,
       ar.fingerprint as reviewer_fp, coalesce(s.scope_level, 'no_scope_row') as scope_level
  from public.seo_editorial_reviews e
  join public.seo_website_page_master p on p.page_fingerprint = e.page_fp
  join public.brands b on p.brand_id in (b.id::text, b.brand_slug)
  join public.seo_authors_reviewers ar on ar.fingerprint = e.reviewer_fp and ar.authority_program = 'active'
  left join lateral (
        select sc.scope_level from public.seo_reviewer_scope sc
         where sc.author_id = ar.id and sc.brand_id = b.id
           and (sc.cluster_slug = p.cluster_id or sc.cluster_slug = '*')
         order by (sc.cluster_slug = '*')          -- exact cluster first
         limit 1) s on true
 where e.review_type = 'medical'
   and e.review_status in ('pending','in_progress','approved')
   and coalesce(s.scope_level, 'excluded') = 'excluded';
revoke all on public.v_review_scope_violations from anon, authenticated;

-- 2 · medical_director everywhere
update public.seo_doctor_assignments d
   set role_at_brand = 'medical_director',
       display_title = '{"th":"ผู้อำนวยการแพทย์","en":"Medical Director"}'::jsonb,
       updated_at = now()
  from public.seo_authors_reviewers ar
 where ar.id = d.author_id and ar.fingerprint = 'auth_E964C7C14EED40E4'
   and d.ended_at is null and d.role_at_brand is distinct from 'medical_director';

insert into public.seo_doctor_assignments
       (fingerprint, fingerprint_display_name, author_id, author_fp, brand_id, role_at_brand, is_primary_role, display_title, sync_state)
select 'docasg_' || upper(substr(md5(random()::text || clock_timestamp()::text || b.brand_slug), 1, 16)),
       upper(substr(md5(random()::text || b.brand_slug), 1, 6)) || '::medical_director',
       ar.id, ar.fingerprint, b.id, 'medical_director', false,
       '{"th":"ผู้อำนวยการแพทย์","en":"Medical Director"}'::jsonb, 'flat_loaded'
  from public.seo_authors_reviewers ar
  join public.brands b on b.brand_slug = any (ar.brand_scope)
 where ar.fingerprint = 'auth_E964C7C14EED40E4'
   and not exists (select 1 from public.seo_doctor_assignments d
                    where d.author_id = ar.id and d.brand_id = b.id and d.ended_at is null);

-- 3 · VTH: reviews everything
insert into public.seo_reviewer_scope (author_id, brand_id, cluster_slug, scope_level, basis, decided_by, notes)
select ar.id, b.id, '*', 'primary',
       'Medical director of VTH BioDent; operator ruling 2026-11-29: reviews all VTH content',
       'operator', 'P1c'
  from public.seo_authors_reviewers ar, public.brands b
 where ar.fingerprint = 'auth_E964C7C14EED40E4' and b.brand_slug = 'vth-biodent'
on conflict (author_id, brand_id, cluster_slug) do nothing;

do $$
declare n int; m int; v int;
begin
  select count(*), count(*) filter (where d.role_at_brand = 'medical_director') into n, m
    from public.seo_doctor_assignments d join public.seo_authors_reviewers ar on ar.id = d.author_id
   where ar.fingerprint = 'auth_E964C7C14EED40E4' and d.ended_at is null;
  select count(*) into v from public.v_review_scope_violations where brand_slug = 'vth-biodent';
  if n < 8 or m <> n then raise exception 'P1c: expected 8 medical_director assignments, got % of %', m, n; end if;
  if v <> 0 then raise exception 'P1c: vth-biodent still has % scope violations', v; end if;
end $$;

commit;
