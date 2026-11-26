#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""check-translation-rows.py — page_master translation rows follow Lì'fya (DR-087) §2.

Read-only. Needs SUPABASE_SERVICE_KEY (env, EYWA_SECRETS_ENV, or .secrets/supabase.env found by
walking up from the working directory — see ../citation-gates/eywa_supabase.py).

    python3 check-translation-rows.py --brand vth-biodent
    python3 check-translation-rows.py --brand vth-biodent --list src/data/translated-pages.json

Row rules (every brand):
  R1  translation row fingerprint = <source fp>-<page_language>, slug = <source slug>-<page_language>
  R2  source row exists, and lists the translation in translations_versions_fps (and back)
  R3  translation_status: NULL on source rows; pending/in_progress/live/stale on translation rows
  R4  a Live translation row is 'live' or 'stale'; a 'live' row is Live
  R5  nav_label and sitemap_node_id are NULL on translation rows
  R7  parent_page_fp, when set, is a real row
  R8  Chinese is zh-cn (no bare 'zh')
With --list (the brand's one list of translated pages, {"pages": {"<thai path>": ["en", ...]}}):
  L1  every listed (path, locale) has a translation row
  L2  every Live translation row is listed
Warnings (do not fail): W1 no 'REVIEW LEVEL (Lì'fya L4): <level>' line in reconciliation_notes,
  level = machine-drafted | agent-reviewed | native-reviewed (the first word after the colon) ·
  W2 no target keyword and no flag_review saying why (vth uses 'structural-exempt').
Exit 1 on any finding.
"""
import argparse
import json
import os
import re
import sys
from urllib.parse import urlparse

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'citation-gates'))
from eywa_supabase import fetch  # noqa: E402

VOCAB = {'pending', 'in_progress', 'live', 'stale'}
LEVELS = ('machine-drafted', 'agent-reviewed', 'native-reviewed')
LEVEL_RE = re.compile(r'REVIEW LEVEL[^:\n]*:\s*(%s)' % '|'.join(LEVELS))
COLS = ('page_fingerprint,slug,page_language,translation_status,source_translation_fp,'
        'translations_versions_fps,status,canonical_url,parent_page_fp,target_keyword_fp,'
        'flag_review,nav_label,sitemap_node_id,reconciliation_notes')


def path_of(url):
    p = urlparse(url or '').path or '/'
    return p if p.endswith('/') else p + '/'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--brand', required=True, help='brand_id slug, e.g. vth-biodent')
    ap.add_argument('--list', help="translated-pages.json (omit if the brand has none)")
    args = ap.parse_args()

    rows = fetch('seo_website_page_master', COLS, '&brand_id=eq.' + args.brand, order='page_fingerprint')
    if not rows:
        sys.exit(f'check-translation-rows: brand {args.brand!r} has no rows — wrong slug?')
    by = {r['page_fingerprint']: r for r in rows}
    src = [r for r in rows if not r['source_translation_fp']]
    tr = [r for r in rows if r['source_translation_fp']]
    E, W = [], []
    levels = {}  # locale -> {level: count}, Live rows only

    for r in src:
        if r['translation_status'] is not None:
            E.append(f"R3 source {r['page_fingerprint']}: translation_status {r['translation_status']!r}, must be NULL")
        for fp in r['translations_versions_fps'] or []:
            t = by.get(fp)
            if not t or t['source_translation_fp'] != r['page_fingerprint']:
                E.append(f"R2 source {r['page_fingerprint']} lists {fp}, which is not its translation")

    for r in tr:
        fp, loc, ts = r['page_fingerprint'], r['page_language'], r['translation_status']
        s = by.get(r['source_translation_fp'])
        if loc == 'zh':
            E.append(f'R8 {fp}: page_language zh, use zh-cn')
        if not s:
            E.append(f"R2 {fp}: source {r['source_translation_fp']} not found")
        else:
            if fp != f"{s['page_fingerprint']}-{loc}":
                E.append(f"R1 {fp}: expected {s['page_fingerprint']}-{loc}")
            if r['slug'] != f"{s['slug']}-{loc}":
                E.append(f"R1 {fp}: slug {r['slug']!r}, expected {s['slug']}-{loc}")
            if fp not in (s['translations_versions_fps'] or []):
                E.append(f"R2 {fp}: missing from {s['page_fingerprint']}.translations_versions_fps")
        if ts not in VOCAB:
            E.append(f'R3 {fp}: translation_status {ts!r}')
        if r['status'] == 'Live' and ts not in ('live', 'stale'):
            E.append(f'R4 {fp}: Live but translation_status {ts!r} (stamp-live should set live)')
        if ts == 'live' and r['status'] != 'Live':
            E.append(f"R4 {fp}: translation_status live but status {r['status']!r}")
        if r['nav_label'] or r['sitemap_node_id']:
            E.append(f'R5 {fp}: nav_label/sitemap_node_id must be NULL on a translation row')
        if not r['target_keyword_fp'] and not r['flag_review']:
            W.append(f'W2 {fp}: no keyword and no flag_review saying it is deliberate (DR-048)')
        if r['parent_page_fp'] and r['parent_page_fp'] not in by:
            E.append(f"R7 {fp}: parent {r['parent_page_fp']} not found")
        m = LEVEL_RE.search(r['reconciliation_notes'] or '')
        if not m:
            W.append(f"W1 {fp}: no 'REVIEW LEVEL (Lì'fya L4): machine-drafted|agent-reviewed|native-reviewed' "
                     f'in reconciliation_notes (SOP L4)')
        if r['status'] == 'Live':
            lv = levels.setdefault(loc, {})
            lv[m.group(1) if m else 'unrecorded'] = lv.get(m.group(1) if m else 'unrecorded', 0) + 1

    if args.list:
        pages = json.load(open(args.list, encoding='utf-8'))['pages']
        # Thai path -> source row, from Live source rows' canonical_url
        by_path = {path_of(r['canonical_url']): r for r in src if r['status'] == 'Live' and r['canonical_url']}
        listed = set()
        for p, locs in pages.items():
            s = by_path.get(p if p.endswith('/') else p + '/')
            if not s:
                E.append(f'L1 list path {p}: no Live source row with that canonical_url')
                continue
            for loc in locs:
                listed.add((s['page_fingerprint'], loc))
                if f"{s['page_fingerprint']}-{loc}" not in by:
                    E.append(f"L1 list {p} [{loc}]: no row {s['page_fingerprint']}-{loc}")
        for r in tr:
            if r['status'] == 'Live' and (r['source_translation_fp'], r['page_language']) not in listed:
                E.append(f"L2 {r['page_fingerprint']}: Live but not in {os.path.basename(args.list)}")

    for w in W:
        print('WARN ', w)
    for e in E:
        print('ERROR', e)
    langs = sorted({r['page_language'] for r in tr})
    if levels:
        print('review level of Live translations (native review flag):')
        for loc in sorted(levels):
            print(f'  {loc:6} ' + ' · '.join(f'{k} {v}' for k, v in sorted(levels[loc].items())))
    print(f'check-translation-rows {args.brand}: {len(src)} source, {len(tr)} translation rows '
          f'({", ".join(langs) or "none"}), {len(E)} error(s), {len(W)} warning(s)')
    sys.exit(1 if E else 0)


if __name__ == '__main__':
    main()
