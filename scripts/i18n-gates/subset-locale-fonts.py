#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""subset-locale-fonts.py — build a brand's self-hosted locale webfonts as subsets.

Lì'fya (DR-087) SOP §4 F2–F4. Why self-host: vth's Japanese pages pulled a 344 KB
render-blocking Google Fonts stylesheet, and its Korean font had no unicode-range, so every
weight downloaded the whole font. One subset file per face, all weights in it (variable wght),
served from /fonts/. Do NOT preload these (FCP 1.9 s vs 1.1 s measured on vth).

Run from the brand's web/ directory. The plan is web/src/data/locale-fonts.json
(copy locale-fonts.example.json). A face with "scan" is subset to the characters its locale's
built pages actually use, so after adding or editing a page in that locale:

    npm run build && npm run fonts:subset && npm run build

Writes each font, stamps its content hash into fonts.css (`…woff2?v=<8 hex>`, because /fonts/*
is cached immutable for a year), and writes the coverage file check-fonts.py reads.
Sources are not in any repo: download them once into $FONT_SRC (or the plan's "source_dir").
Needs: pip install fonttools brotli
"""
import hashlib
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from locale_fonts import RANGES, TRACKED, load_plan, page_texts  # noqa: E402

from fontTools.subset import Options, Subsetter  # noqa: E402
from fontTools.ttLib import TTFont  # noqa: E402
from fontTools.varLib import instancer  # noqa: E402


def stamp_version(css_path, out, dest):
    digest = hashlib.sha1(open(dest, 'rb').read()).hexdigest()[:8]
    css = open(css_path, encoding='utf-8').read()
    new, n = re.subn(r"(url\('/fonts/%s)(?:\?v=[0-9a-f]+)?('\))" % re.escape(out),
                     r"\g<1>?v=%s\g<2>" % digest, css)
    if n < 1:  # one file may back several @font-face rules (vth: Arabic face reused for Latin on /my/)
        sys.exit(f'expected at least one url(/fonts/{out}) in {css_path}, found none')
    if new != css:
        open(css_path, 'w', encoding='utf-8').write(new)


def build(plan, src_dir, face, extra):
    # recalcTimestamp=False keeps the source's own timestamp, so a re-run on unchanged text
    # reproduces the committed file byte for byte.
    font = TTFont(os.path.join(src_dir, face['src']), recalcTimestamp=False)
    opt = Options()
    # Complex scripts (Arabic, Myanmar) need every shaping feature; for the rest fontTools'
    # default set is what a page uses ('*' nearly doubled the Japanese file).
    if face.get('all_features'):
        opt.layout_features = ['*']
    opt.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]  # keep the licence strings
    opt.notdef_outline = True
    opt.flavor = 'woff2'
    unicodes = set().union(*(RANGES[r] for r in face['ranges'])) | extra
    sub = Subsetter(opt)
    sub.populate(unicodes=sorted(unicodes))
    sub.subset(font)
    # Narrow the axes AFTER subsetting: instancing first drops gvar entries the subsetter
    # then fails to find (Inter's `space.tf`).
    limits = {k: tuple(v) if isinstance(v, list) else v for k, v in face.get('limits', {}).items()}
    if limits:
        font = instancer.instantiateVariableFont(font, limits)
    font.flavor = 'woff2'
    dest = os.path.join(plan['out_dir'], face['out'])
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    font.save(dest)
    stamp_version(plan['css'], face['out'], dest)
    have = set(TTFont(dest).getBestCmap())
    print(f"  {face['locale']:5} {face['out']:44} {os.path.getsize(dest) / 1024:7.1f} KB  {len(have)} glyph codes")
    return have


def main():
    plan = load_plan()
    src_dir = os.environ.get('FONT_SRC') or plan.get('source_dir')
    if not src_dir or not os.path.isdir(src_dir):
        sys.exit(f'font sources not found ({src_dir!r}) — set FONT_SRC or "source_dir" in the plan')
    print(f'subset-locale-fonts: sources {src_dir}')
    coverage = {}
    for face in plan['faces']:
        extra = set()
        scan = face.get('scan')
        if scan:
            for _, text in page_texts(plan['dist'], face['locale']):
                extra.update(ord(c) for c in text if TRACKED[scan](ord(c)))
        have = build(plan, src_dir, face, extra)
        if scan:
            coverage[face['locale']] = ''.join(sorted(chr(c) for c in have if TRACKED[scan](c)))
    with open(plan['coverage'], 'w', encoding='utf-8') as fh:
        fh.write(json.dumps({
            '_doc': 'Written by subset-locale-fonts.py (eywa-protocol-spec/scripts/i18n-gates). The characters the committed scan faces contain. check-fonts.py fails when a page uses one that is not here — re-run `npm run fonts:subset`.',
            **coverage,
        }, ensure_ascii=False, indent=2) + '\n')
    print('  coverage: ' + ', '.join(f'{k} {len(v)}' for k, v in coverage.items()) + f" -> {plan['coverage']}")


if __name__ == '__main__':
    main()
