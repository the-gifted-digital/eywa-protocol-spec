#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""check-translation-freshness.py — a translated page must not silently fall behind its Thai source.

Lì'fya (DR-087) SOP L9. page_master cannot say when a Thai page's *words* changed (updated_at moves
on every metadata write, and the copy lives in the brand's code), so the brand commits a snapshot
of each listed Thai page's built text at the moment its translations matched it:

    <snapshots>/<page>.txt     (default src/data/translation-sources/; '/' is index.txt)

and this gate compares the freshly built Thai page with that snapshot.

    python3 check-translation-freshness.py --brand vth-biodent --list src/data/translated-pages.json
    python3 check-translation-freshness.py ... --accept /beyond-the-chair/    # or --accept-all

Run from the brand's web/ directory after the build. Needs the Supabase key (read-only).
  F0  listed page has no snapshot                          ERROR — translate, then --accept
  F1  Thai text changed, a translation row is still 'live'  ERROR — prints the diff and the SQL
                                                             that marks the rows 'stale'. Only a
      WARN once the brand's deploy step hashes content (page_master.content_hash set): then the
      deploy dates the change and marks the rows stale itself (v_translation_freshness)
  F2  Thai text changed, rows already 'stale'/'in_progress' WARN  — retranslation pending
  F3  Thai text matches the snapshot, a row is 'stale'       WARN  — retranslated? flip it back
--accept rewrites the snapshot: do it only when every locale of that page matches the Thai text
again (retranslated, or the change does not touch meaning — say which in the commit message).
"""
import argparse
import difflib
import html
import json
import os
import re
import sys
from urllib.parse import urlparse

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'citation-gates'))

BLOCK = re.compile(r'</?(?:p|h[1-6]|li|ul|ol|div|section|article|header|footer|figure|figcaption|'
                   r'blockquote|table|tr|td|th|br|dt|dd|summary|details|nav|aside)\b[^>]*>', re.I)
ATTR = re.compile(r'\b(?:alt|title|aria-label|placeholder)="([^"]*)"')


def page_text(dist, path):
    """Visible text of <main> minus <time> dates (plus alt/title/aria-label), one block per line."""
    f = os.path.join(dist, path.strip('/'), 'index.html')
    if not os.path.exists(f):
        sys.exit(f'{f} missing — build first. A gate that cannot run is not a gate that passed.')
    doc = open(f, encoding='utf-8').read()
    m = re.search(r'<main\b.*?</main>', doc, re.S)
    if not m:
        sys.exit(f'{f}: no <main> — the snapshot needs one landmark to read')
    # <time> is skipped: a date is not content (and stamp-live's hash skips it the same way).
    body = re.sub(r'<(script|style|template|time)\b.*?</\1>', ' ', m.group(0), flags=re.S)
    attrs = ATTR.findall(body)
    body = re.sub(r'<[^>]+>', ' ', BLOCK.sub('\n', body))
    lines = [re.sub(r'\s+', ' ', html.unescape(x)).strip() for x in body.split('\n')]
    lines += [html.unescape(a).strip() for a in attrs]
    return '\n'.join(x for x in lines if x) + '\n'


def snap_name(path):
    return (path.strip('/').replace('/', '__') or 'index') + '.txt'


def path_of(url):
    p = urlparse(url or '').path or '/'
    return p if p.endswith('/') else p + '/'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--brand', required=True)
    ap.add_argument('--list', required=True, help='translated-pages.json')
    ap.add_argument('--snapshots', default='src/data/translation-sources')
    ap.add_argument('--dist', default='dist')
    ap.add_argument('--accept', action='append', default=[], metavar='THAI_PATH')
    ap.add_argument('--accept-all', action='store_true')
    args = ap.parse_args()

    pages = json.load(open(args.list, encoding='utf-8'))['pages']
    norm = {(p if p.endswith('/') else p + '/'): locs for p, locs in pages.items()}

    if args.accept or args.accept_all:
        targets = list(norm) if args.accept_all else [p if p.endswith('/') else p + '/' for p in args.accept]
        os.makedirs(args.snapshots, exist_ok=True)
        for p in targets:
            if p not in norm:
                sys.exit(f'{p} is not in {args.list}')
            with open(os.path.join(args.snapshots, snap_name(p)), 'w', encoding='utf-8') as fh:
                fh.write(page_text(args.dist, p))
            print(f'accepted {p} -> {args.snapshots}/{snap_name(p)}')
        print('Commit the snapshot with the translation (or say in the message why the change needs none).')
        return

    from eywa_supabase import fetch  # noqa: E402 — only the gate needs the key, not --accept
    cols = 'page_fingerprint,page_language,translation_status,source_translation_fp,status,canonical_url'
    try:  # content_hash arrives with migration 2026-11-26_page_content_dates_translation_freshness.sql
        rows = fetch('seo_website_page_master', cols + ',content_hash', '&brand_id=eq.' + args.brand,
                     order='page_fingerprint')
    except (SystemExit, Exception):
        rows = fetch('seo_website_page_master', cols, '&brand_id=eq.' + args.brand, order='page_fingerprint')
    hashed = {r['page_fingerprint'] for r in rows if r.get('content_hash')}
    src = {path_of(r['canonical_url']): r['page_fingerprint'] for r in rows
           if not r['source_translation_fp'] and r['status'] == 'Live' and r['canonical_url']}
    tr = {}
    for r in rows:
        if r['source_translation_fp']:
            tr.setdefault(r['source_translation_fp'], []).append(r)

    E, W = [], []
    for p, locs in norm.items():
        snap = os.path.join(args.snapshots, snap_name(p))
        fp = src.get(p)
        mine = [r for r in tr.get(fp, []) if r['page_language'] in locs]
        if not os.path.exists(snap):
            E.append(f'F0 {p}: no snapshot {snap} — once its translations match the Thai page, run --accept {p}')
            continue
        old, cur = open(snap, encoding='utf-8').read(), page_text(args.dist, p)
        live = [r['page_fingerprint'] for r in mine if r['translation_status'] == 'live']
        stale = [r['page_fingerprint'] for r in mine if r['translation_status'] == 'stale']
        if old != cur:
            diff = list(difflib.unified_diff(old.splitlines(), cur.splitlines(), 'translated-from', 'thai-now',
                                             lineterm='', n=0))
            shown = '\n      '.join(diff[2:22]) + ('\n      …' if len(diff) > 22 else '')
            if live and fp in hashed:
                # The brand's deploy step hashes content and dates it (stamp-live): shipping this marks
                # the rows stale by itself. Blocking the deploy would stop exactly that from happening.
                W.append(f'F1 {p}: the Thai text changed since it was translated; {len(live)} row(s) still '
                         f"'live' — this deploy's stamp-live dates the change and marks them stale. "
                         f"Changed:\n      {shown}")
            elif live:
                E.append(f'F1 {p}: the Thai text changed since it was translated, but {len(live)} row(s) are '
                         f"still 'live'. Changed:\n      {shown}\n    Mark them (operator runs it):\n"
                         f"      UPDATE seo_website_page_master SET translation_status='stale' "
                         f"WHERE brand_id='{args.brand}' AND source_translation_fp='{fp}' "
                         f"AND translation_status='live';\n"
                         f'    or, if the change does not touch meaning in any language: --accept {p}')
            else:
                W.append(f'F2 {p}: Thai text changed, rows marked stale/in progress — retranslation pending')
        elif stale:
            W.append(f"F3 {p}: Thai text matches the snapshot but {', '.join(stale)} still 'stale' — "
                     f"retranslated? set them back to 'live'")

    for w in W:
        print('WARN ', w)
    for e in E:
        print('ERROR', e)
    print(f'check-translation-freshness {args.brand}: {len(norm)} translated page(s), '
          f'{len(E)} error(s), {len(W)} warning(s)')
    sys.exit(1 if E else 0)


if __name__ == '__main__':
    main()
