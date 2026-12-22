-- K11a2 · page plan data: 14 utility pages are noindex on the live site but still 'index' in the plan · 2026-12-23
-- Opt-in, thank-you, policy, terms and test pages. The plan is set to match the live page; the websites don't change.
-- Needs K11a first. Undo: set index_directive back to 'index' for the same list.

begin;

update public.seo_website_page_master p set index_directive = 'noindex'
  from (values
    ('clearisma','opt-in'), ('clearisma','thankyou-page'), ('clearisma','review-opt-in'), ('clearisma','blog-thankyoupage'),
    ('clearisma','pdpa-user-privacy'),
    ('tc-smile-dental','tc-smile-opt-in'), ('tc-smile-dental','test-wpml'), ('tc-smile-dental','tcsmile-blog-opt-in'),
    ('tc-smile-dental','tcsmile-home-opt-in'), ('tc-smile-dental','terms'), ('tc-smile-dental','cookie-policy'),
    ('tc-smile-dental','privacy-policy'), ('tc-smile-dental','thank-you-page'),
    ('the-face-by-vertex','opt-in')
  ) v(brand, slug)
 where p.brand_id = v.brand and p.slug = v.slug and p.status = 'Live' and p.index_directive = 'index';   -- expect UPDATE 14

select console.generate_alerts();   -- closes the 14 matching alerts

commit;
