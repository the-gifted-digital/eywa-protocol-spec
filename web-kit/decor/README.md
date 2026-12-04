# web-kit · decor — Seasonal Decor layer (DR-089)

Site-wide festival overlay for Astro brands: falling snow + an occasional character
crossing the screen (Santa's sleigh: reindeer and sleigh as separate sprite strips, live
SVG reins on spring physics). Date-gated in the browser (Asia/Bangkok), off by itself
outside its window, gone under `prefers-reduced-motion`.

**Origin:** Deezy Dental — `the-gifted-digital/eywa-deezy` commits `515193eb` (sleigh rig)
and `70ba1343` (load after `load` + 4 s). Earlier snow-only version: smile-scape.

## Zero CWV cost — keep it that way

The page ships one empty `<div id="decor-root">` and an inline bootstrap with no imports.
The runtime (~7 KB, its own bundle via `?worker&url`) is injected 4 s after `load`; sprites
load at the first crossing. Deezy homepage A/B (Lighthouse, mobile ×5 / desktop ×3):
LCP 3,754 vs 3,755 ms mobile, 825 vs 825 ms desktop.

- Never add another import to the bootstrap `<script>` in `DecorLayer.astro`: Astro stops
  inlining it, and the external module request lands before LCP (+140 ms on Deezy mobile).
- `?worker&url` must stay in the `<script>`, not the frontmatter: the server build does not
  emit the file.
- Measure on a page that renders decor, on vs off, same page.

## Install (brand `web/`)

```bash
node "$EYWA_SPEC/web-kit/decor/sync.mjs" --web web
```

Copies `files/` into the brand (`src/lib/decor/`, `src/components/DecorLayer.astro`,
`public/images/decor/`) and creates `src/lib/decor/decor.config.ts` from
`decor.config.example.ts` if it is missing. Then:

1. Render `<DecorLayer enabled={decor} />` once in the base layout, before `</body>`; give
   the layout a `decor?: boolean` prop (default `true`) so a page can opt out.
2. Set the schedule and snow colours in `decor.config.ts` (brand-owned, never synced).
3. List Tabler Icons (MIT) in the brand's THIRD-PARTY-NOTICES.
4. Add npm scripts and a warning-only CI step, as Deezy does:
   `"decor:sync"` / `"decor:check"` → `sync.mjs --web .` / `--web . --check`.

Preview any day with `?decor=<preset key>`; `?decor=off` turns it off.

## Updating

Edit `files/` here, never the brand copy. Brands pick it up with `npm run decor:sync` when
they are ready. `decor:check` reports drift and exits 1; run it in CI as a warning only, so
an upstream edit never blocks a brand's deploy.

## Other festivals

A preset is `{ key, start, end, repeatYearly?, theme: 'snow', motifs, density?, locales? }`.
Only the `snow` theme and the `santa-sleigh` motif exist today. A new motif (Songkran,
Chinese New Year, Loy Krathong) = sprite strips in `files/public/images/decor/` + a branch in
`decor-run.ts` + a `DecorMotif` value in `decor.ts`, added here so every brand gets it.

The sleigh sprites were cut from the "Reindeer on the run" Lottie the Deezy operator
supplied. Confirm its licence covers another brand before shipping it there.
