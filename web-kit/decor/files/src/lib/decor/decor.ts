// SHARED — EYWA web-kit `decor` (eywa-protocol-spec/web-kit/decor, DR-089).
// Edit upstream, then `npm run decor:sync`. Origin: Deezy Dental (515193eb, 70ba1343).
// Seasonal "Decor layer" — types + pure scheduling logic for a temporary,
// date-gated decorative overlay (snow + an occasional crossing motif).
//
// Brand schedule + colours live in ./decor.config.ts (brand-owned, never synced).
// The site is statically built, so the date gate is evaluated in the browser
// (see decor-run.ts). Timezone is pinned to Asia/Bangkok so every visitor
// flips on/off at the same wall-clock regardless of their device timezone.

/** Page locale as `<html lang>` gives it, lower-cased (e.g. 'th', 'en', 'zh-cn'). */
export type Locale = string;
export type DecorTheme = 'snow';
export type DecorMotif = 'santa-sleigh';
export type SnowDensity = 'light' | 'medium' | 'heavy';

export interface DecorPreset {
  /** Stable id; also the `?decor=<key>` preview-override value. */
  key: string;
  /** Window start, inclusive. 'MM-DD' or 'YYYY-MM-DD'. */
  start: string;
  /** Window end, inclusive. 'MM-DD' or 'YYYY-MM-DD'. */
  end: string;
  /** Compare MM-DD only (ignore year); supports year-wrapping windows. */
  repeatYearly?: boolean;
  theme: DecorTheme;
  /** Crossing motifs — one is chosen at random per crossing. */
  motifs: DecorMotif[];
  /** Snowfall density (default 'medium'). */
  density?: SnowDensity;
  /** Restrict to these locales; omit = all locales. */
  locales?: Locale[];
  /** Per-preset kill switch (default true). */
  enabled?: boolean;
}

/** "Today" in Asia/Bangkok as 'YYYY-MM-DD' (timezone-pinned, not device-local). */
export function todayInBangkok(now: Date = new Date()): string {
  // en-CA renders ISO-style YYYY-MM-DD.
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Bangkok',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(now);
}

/** Take the 'MM-DD' tail of a 'MM-DD' or 'YYYY-MM-DD' string. */
function md(date: string): string {
  return date.length > 5 ? date.slice(5) : date;
}

function inWindow(preset: DecorPreset, today: string): boolean {
  if (preset.repeatYearly) {
    const day = md(today);
    const start = md(preset.start);
    const end = md(preset.end);
    // Non-wrapping window (e.g. 12-01..12-31): simple inclusive range.
    if (start <= end) return day >= start && day <= end;
    // Wrapping window (e.g. 12-24..01-02): match either tail of the year.
    return day >= start || day <= end;
  }
  // One-off windows must use full 'YYYY-MM-DD'. A bare 'MM-DD' here would never
  // match (lexicographically a real 'YYYY-..' is always > 'MM-..'), so fail closed
  // and warn rather than silently never showing. Use repeatYearly:true for MM-DD.
  if (preset.start.length <= 5 || preset.end.length <= 5) {
    if (import.meta.env && import.meta.env.DEV) {
      console.warn(
        `[decor] preset "${preset.key}": one-off dates must be YYYY-MM-DD ` +
          `(got ${preset.start}..${preset.end}); set repeatYearly:true for an annual MM-DD window.`,
      );
    }
    return false;
  }
  // One-off explicit dates: ISO strings compare lexicographically.
  return today >= preset.start && today <= preset.end;
}

/**
 * Resolve which decor preset (if any) should be active.
 * @param presets   Ordered list; first match wins.
 * @param today     'YYYY-MM-DD' in the target timezone (see todayInBangkok).
 * @param locale    Current page locale.
 * @param override  From `?decor=` — a preset key forces it on (ignoring date /
 *                  locale / enabled); 'off' forces null; unknown keys are ignored.
 */
export function resolveActiveDecor(
  presets: DecorPreset[],
  today: string,
  locale: Locale,
  override?: string | null,
): DecorPreset | null {
  if (override) {
    if (override === 'off') return null;
    const forced = presets.find((p) => p.key === override);
    if (forced) return forced;
    // Unknown key → ignore the override, continue with normal date logic.
  }

  for (const preset of presets) {
    if (preset.enabled === false) continue;
    if (preset.locales && !preset.locales.includes(locale)) continue;
    if (inWindow(preset, today)) return preset;
  }
  return null;
}
