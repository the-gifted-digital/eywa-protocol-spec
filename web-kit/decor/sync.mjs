#!/usr/bin/env node
// EYWA web-kit `decor` — copy the shared files into a brand's Astro `web/` dir, or check them.
//   node sync.mjs --web <brand>/web            copy (overwrites shared files, never decor.config.ts)
//   node sync.mjs --web <brand>/web --check    report drift, exit 1 if any (CI runs it as a warning)
import { readdirSync, readFileSync, writeFileSync, mkdirSync, existsSync, statSync } from 'node:fs';
import { join, dirname, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const kit = dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const web = args[args.indexOf('--web') + 1];
const check = args.includes('--check');
if (!args.includes('--web') || !web || !existsSync(web)) {
  console.error('usage: node sync.mjs --web <brand web dir> [--check]');
  process.exit(2);
}

const walk = (d) => readdirSync(d).flatMap((n) => (statSync(join(d, n)).isDirectory() ? walk(join(d, n)) : [join(d, n)]));
const src = join(kit, 'files');
let drift = 0;
for (const f of walk(src)) {
  const rel = relative(src, f);
  const dest = join(web, rel);
  const same = existsSync(dest) && readFileSync(dest).equals(readFileSync(f));
  if (check) {
    if (!same) { drift++; console.log(`drift: ${rel}${existsSync(dest) ? '' : ' (missing)'}`); }
  } else if (!same) {
    mkdirSync(dirname(dest), { recursive: true });
    writeFileSync(dest, readFileSync(f));
    console.log(`synced: ${rel}`);
  }
}
const cfg = join(web, 'src/lib/decor/decor.config.ts');
if (!existsSync(cfg)) {
  if (check) { drift++; console.log('missing: src/lib/decor/decor.config.ts (brand-owned)'); }
  else { writeFileSync(cfg, readFileSync(join(kit, 'decor.config.example.ts'))); console.log('created: src/lib/decor/decor.config.ts from the example — set your schedule + colours'); }
}
if (check) {
  console.log(drift ? `decor web-kit: ${drift} file(s) differ from eywa-protocol-spec/web-kit/decor` : 'decor web-kit: in sync');
  process.exit(drift ? 1 : 0);
}
