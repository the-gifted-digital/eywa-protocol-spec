# i18n gates — Lì'fya (DR-087)

Shared gates for translated pages. Brands do **not** copy these: `package.json` calls them in
place through `EYWA_SPEC` (CI checks spec out and sets it; locally the default is the sibling
checkout `../../../eywa-protocol-spec` from a brand's `web/`). Run every one from the brand's `web/`
directory. SOP: `Lifya_Translation_SOP_v1_0.md` §6.

| script | needs | fails when |
|---|---|---|
| `check-hreflang.py` | a build (`dist/`) | a page lacks itself or x-default in its alternates · an alternate points at a page that is not built or is noindex · two pages in a cluster list different alternates · a hreflang repeats. `--self-test` proves it on a fake site |
| `check-translation-rows.py --brand <slug> [--list src/data/translated-pages.json]` | Supabase key | a translation row breaks the row convention (fp/slug `-<locale>`, source links, `translation_status` vocabulary, NULL on source rows, Live ↔ `live`, nav/sitemap NULL, no bare `zh`) · the translated-pages list and Live rows disagree. Warns on a missing `REVIEW LEVEL (Lì'fya L4): machine-drafted\|agent-reviewed\|native-reviewed` line / keyword without `flag_review`, and prints the review level per locale (native-review flag) |
| `check-translation-freshness.py --brand <slug> --list …` | a build + Supabase key | a listed Thai page's built `<main>` text differs from its committed snapshot (`src/data/translation-sources/<page>.txt`) while a translation row is still `live` — prints the diff and the `stale` SQL. `--accept <path>` / `--accept-all` rewrites the snapshot once the translations match again |
| `subset-locale-fonts.py` | fontTools + brotli, font sources | (tool, not a gate) cuts the brand's self-hosted locale fonts from `web/src/data/locale-fonts.json`, stamps `?v=<hash>` into fonts.css, writes the coverage file |
| `check-fonts.py` | a build | a page uses a character its subset font lacks · a font URL in fonts.css carries a stale hash |

`locale_fonts.py` is shared by the two font scripts. `locale-fonts.example.json` is vth-biodent's
plan — copy it, keep the locales you ship. The DB helper is `../citation-gates/eywa_supabase.py`
(key: `SUPABASE_SERVICE_KEY`, else `EYWA_SECRETS_ENV`, else `.secrets/supabase.env` above the cwd).

## Wiring (vth-biodent, 2026-11-26)

```json
"fonts:subset": "python3 \"${EYWA_SPEC:-../../../eywa-protocol-spec}/scripts/i18n-gates/subset-locale-fonts.py\"",
"check:fonts": "python3 \"${EYWA_SPEC:-../../../eywa-protocol-spec}/scripts/i18n-gates/check-fonts.py\"",
"check:hreflang": "python3 \"${EYWA_SPEC:-../../../eywa-protocol-spec}/scripts/i18n-gates/check-hreflang.py\"",
"check:translation-rows": "python3 \"${EYWA_SPEC:-../../../eywa-protocol-spec}/scripts/i18n-gates/check-translation-rows.py\" --brand vth-biodent --list src/data/translated-pages.json"
```

`check:hreflang` is chained into `check:links` and `check:translation-rows` into `check:indexable`
(the step that already has the key), so the CI workflow did not change.

Verified 2026-11-26: vth 70 pages / 7 clusters 0 findings · 769 source + 63 translation rows 0/0 ·
the subset tool reproduces vth's committed fonts byte for byte · deezy-dental rows 0 errors,
153 warnings (W2 — deezy has no `structural-exempt` convention).

Content dates (2026-11-26, SOP v1.3 D10): migration `migrations/2026-11-26_page_content_dates_translation_freshness.sql` adds `content_updated_at` + `content_hash` and the view `v_translation_freshness`; a brand's deploy step hashes each built page's `<main>` text (dates in `<time>` skipped — the same extraction as `check-translation-freshness.py`, vth's JS port verified identical) and dates the change. Once a brand hashes, F1 is a warning: the deploy marks the rows stale itself.

Phase 3 (2026-11-26): `check:translation-freshness` chained after `check:translation-rows`; vth snapshots taken from the build of `89f1186`, when all 63 translations matched their Thai pages (audit 2026-11-26). Proved: a one-word Thai edit fails F1 with the diff.
