# Proposal: page intent contract per page (`seo_website_page_master.page_intent`)

From: smile-scape, 2026-12-14. Status: proposed (operator approved for smile-scape).

## Problem
Pages were named, titled and linked from `page_name` alone. A review of 625 SmileScape pages found 129 with
conflicts: 53 overlaps between sibling pages, 31 seo_titles that promise a different page, 24 forbidden claims.
Writers and nav labels inherit the same drift. The page's purpose lived nowhere as one checkable statement.

## Proposal
New nullable jsonb column `page_intent` on `seo_website_page_master` (additive; no reader breaks):

| key | meaning |
|---|---|
| who | who arrives, in what state |
| question | the main thing they want to know or do |
| gives | what the page promises |
| next | where it sends them (CTA / link) |
| not_here | `[{topic, page}]` topics it does NOT answer and which page owns them (the line between siblings) |
| version | bumped on each change (e.g. GSC shows another question) |
| approved_at / approved_by | set only by the operator |

Rules:
1. The intent must fit the job of its section (brand section charter, e.g. §3 bookable service, §5 the patient's own body words, §6 understanding a topic). A page doing another section's job is SECTION_MISFIT.
2. Review a hub together with its children, so `not_here` splits the topic without gaps or overlap. Overlap is fixed by drawing the line first, merging last.
3. Check intent against the live SERP of the target keyword (page type Google shows) and against what the clinic really offers.
4. nav_label, seo_title, H1 and link anchors derive from the intent.

Migration (already applied to the shared database): `brands/eywa-smile-scape/deployment/supabase-load/2026-12-14_page_intent_column.sql`.
