-- Eight read-only checks of the shared topic (entity) data. Run them in the Supabase SQL editor.
-- From smile-scape, 2026-12-22 (TREE_OF_VOICES TV-042, S-61, S-64, S-66, S-72, S-73, S-77, S-82). Each one was run on the live database that day.

-- 1. Where is one topic used? Looks in every column that ends in _fp or _fps, so no list has to be kept by hand.
--    Run before and after a merge or rename. After it, the old slug must give 0 rows (deprecated relations may stay).
with p(slug) as (values ('old-topic-slug')),
cols as (
  select c.table_name, c.column_name, c.data_type
  from information_schema.columns c join information_schema.tables t using (table_schema, table_name)
  where table_schema = 'public' and t.table_type = 'BASE TABLE' and c.column_name ~ '_fps?$' and c.data_type in ('text', 'ARRAY'))
select table_name, column_name, n from (
  select table_name, column_name,
    (xpath('/row/n/text()', query_to_xml(format('select count(*) as n from public.%I where %L = any(%s)', table_name, slug,
      case when data_type = 'ARRAY' then quote_ident(column_name) || '::text[]' else format('array[%I]', column_name) end), false, true, '')))[1]::text::int as n
  from cols, p) x
where n > 0
order by n desc, 1, 2;

-- 2. What still points to a topic that was merged or dropped, per brand?
with dead as (select entity_fingerprint as fp from seo_entity_graph where entity_lifecycle in ('Merged', 'Dropped')),
used as (
  select 'page main topic' as place, brand_id as owner, primary_entity_fp as fp from seo_website_page_master where status in ('Planned', 'Live')
  union all select 'page related topic', brand_id, unnest(related_entities_fps) from seo_website_page_master where status in ('Planned', 'Live')
  union all select 'keyword', brand, primary_entity_fp from seo_x_ads_keywords_contextual_master
  union all select 'price', b.brand_slug, p.entity_fp from seo_service_prices p left join brands b on b.id = p.brand_id
  union all select 'branch', brand_slug, unnest(coalesce(services_offered_fps, '{}') || coalesce(equipment_at_branch_fps, '{}')) from seo_branches
  union all select 'relation (active)', array_to_string(brand_scope, ','), unnest(array[from_entity_fp, to_entity_fp]) from seo_entity_relationships where status = 'active'
  union all select 'parent of a topic', '-', parent_entity_fp from seo_entity_graph where coalesce(entity_lifecycle, '') not in ('Merged', 'Dropped')
  union all select 'embedding', '-', entity_fp from seo_entity_embeddings)
select place, owner, count(*) as n, string_agg(distinct fp, ', ') as topics
from used join dead using (fp)
group by 1, 2 order by 1, 2;

-- 3. Which topics that pages use have no detail row, or a blank cell that a writer brief needs? Counts from the pages, not from existing rows.
--    A blank left on purpose is fine when the reason is written down.
with used as (
  select brand_id, primary_entity_fp as fp from seo_website_page_master where status in ('Planned', 'Live') and primary_entity_fp is not null
  union select brand_id, unnest(related_entities_fps) from seo_website_page_master where status in ('Planned', 'Live')),
state as (
  select u.brand_id, u.fp,
    case when e.entity_type = 'condition' then c.entity_fp is null
         when e.entity_type in ('treatment', 'procedure') then p.entity_fp is null
         when e.entity_type = 'device' then d.entity_fp is null
         when e.entity_type = 'symptom' then s.entity_fp is null end as no_row,
    case when e.entity_type = 'condition' and c.entity_fp is not null then '' in (coalesce(c.symptoms::text, ''), coalesce(c.risk_factors::text, ''), coalesce(c.patient_explanation_th, '')) or c.symptoms::text in ('{}', '[]') or c.risk_factors::text in ('{}', '[]')
         when e.entity_type in ('treatment', 'procedure') and p.entity_fp is not null then coalesce(p.contraindications::text, '') in ('', '{}', '[]')
         when e.entity_type = 'device' and d.entity_fp is not null then coalesce(d.contraindications::text, '') in ('', '{}', '[]') end as blank
  from used u join seo_entity_graph e on e.entity_fingerprint = u.fp
  left join seo_entity_condition c on c.entity_fp = u.fp
  left join seo_entity_procedures p on p.entity_fp = u.fp
  left join seo_entity_devices d on d.entity_fp = u.fp
  left join seo_entity_symptom s on s.entity_fp = u.fp)
select brand_id, count(*) as topics, count(*) filter (where no_row) as no_detail_row, count(*) filter (where blank) as blank_cell,
  string_agg(fp, ', ' order by fp) filter (where no_row or blank) as which
from state group by 1 order by 2 desc;

-- 4. Relations whose type does not fit the two kinds of topic. Suspects, not errors: read each group before changing it.
select r.edge_type, a.entity_type as from_type, b.entity_type as to_type, count(*) as n,
  string_agg(r.from_entity_fp || ' > ' || r.to_entity_fp, ', ' order by r.from_entity_fp) as pairs
from seo_entity_relationships r
join seo_entity_graph a on a.entity_fingerprint = r.from_entity_fp
join seo_entity_graph b on b.entity_fingerprint = r.to_entity_fp
where r.status = 'active' and (
     (r.edge_type in ('is_a', 'broader_than', 'narrower_than', 'part_of') and a.entity_type <> b.entity_type and 'condition' in (a.entity_type, b.entity_type))
  or (r.edge_type = 'treats' and b.entity_type not in ('condition', 'symptom'))
  or (r.edge_type = 'causes' and a.entity_type in ('treatment', 'procedure', 'device')))
group by 1, 2, 3 order by 4 desc;

-- 5. Diseases that are the main topic of a page and never say when to hurry (S-72). Suspects: some diseases need no such line.
with main as (select distinct brand_id, primary_entity_fp as fp from seo_website_page_master where status in ('Planned', 'Live') and primary_entity_fp is not null),
t as (
  select m.brand_id, m.fp, 'condition' as kind, to_jsonb(c)::text as body from main m join seo_entity_condition c on c.entity_fp = m.fp
  union all select m.brand_id, m.fp, 'symptom', to_jsonb(s)::text from main m join seo_entity_symptom s on s.entity_fp = m.fp)
select brand_id, kind, count(*) as main_topics, count(*) filter (where silent) as no_hurry_word, string_agg(fp, ', ' order by fp) filter (where silent) as which
from (select *, body !~ 'โรงพยาบาล|ฉุกเฉิน|1669|ทันที|โดยเร็ว|รีบ' as silent from t) x
group by 1, 2 order by 1, 2;

-- 6. Source notes (claims) whose limit was written from our own short notes, not from the paper (S-73). Open the paper for each one.
select p.brand_id, p.sitemap_node_id, c.id, s.pubmed_pmid, left(c.supports_claim, 400) as claim
from seo_page_citations c
join seo_website_page_master p on p.page_fingerprint = c.page_fp
join seo_citations s on s.fingerprint = c.citation_fp
where c.status = 'active' and p.status in ('Planned', 'Live') and c.supports_claim ~* 'key_findings'
order by 1, 2;

-- 7. Pages whose list of related topics is the same as another page's and has no relation at all with their own main topic (S-77).
with a as (
  select brand_id, sitemap_node_id, primary_entity_fp, (select array_agg(x order by x) from unnest(related_entities_fps) x) as rel
  from seo_website_page_master where status in ('Planned', 'Live') and cardinality(related_entities_fps) >= 3),
r as (
  select from_entity_fp as x, to_entity_fp as y from seo_entity_relationships where status = 'active'
  union select to_entity_fp, from_entity_fp from seo_entity_relationships where status = 'active'),
s as (
  select a.*, count(*) over (partition by brand_id, rel) as pages_with_list,
    a.primary_entity_fp = any(a.rel) or exists (select 1 from r where r.x = a.primary_entity_fp and r.y = any(a.rel)) as linked
  from a)
select brand_id, sitemap_node_id, primary_entity_fp, rel from s
where pages_with_list > 1 and not linked order by 1, 4, 2;

-- 8. Topics that are the main topic of 10 or more pages (S-82). For each page: is there a more exact topic already?
select brand_id, primary_entity_fp, count(*) as pages, string_agg(sitemap_node_id, ', ' order by sitemap_node_id) as which
from seo_website_page_master
where status in ('Planned', 'Live') and primary_entity_fp is not null and coalesce(page_language, 'th') = 'th'
group by 1, 2 having count(*) >= 10 order by 1, 3 desc;
