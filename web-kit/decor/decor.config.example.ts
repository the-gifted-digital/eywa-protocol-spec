// BRAND-OWNED — this brand's settings for the shared Decor layer (DR-089).
// `decor:sync` creates src/lib/decor/decor.config.ts from this file only when it is
// missing and never overwrites it afterwards. Edit freely.
import type { DecorPreset } from './decor';

// Festival schedule: first match wins. `?decor=<key>` previews a preset any day.
// Annual windows: 'MM-DD' + repeatYearly. One-off windows: full 'YYYY-MM-DD'.
export const DECOR_PRESETS: DecorPreset[] = [
  { key: 'christmas', start: '12-01', end: '12-31', repeatYearly: true, theme: 'snow', motifs: ['santa-sleigh'], density: 'medium' },
];

// Snowflake colours, picked at random per flake. Keep a white pair for dark
// sections and one or two brand tints for light ones.
export const SNOW_COLORS = ['rgba(255,255,255,.95)', 'rgba(255,255,255,.85)', 'rgba(180,200,220,.8)'];
