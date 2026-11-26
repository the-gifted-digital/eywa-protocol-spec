#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""check-fonts.py — a page must not use a character its self-hosted subset font lacks.

Lì'fya (DR-087) SOP §4 F3. Subset faces ("scan" in web/src/data/locale-fonts.json) hold only
the characters the site shipped when they were cut. Add or edit a page and it can contain a
kanji or Hangul syllable the committed file lacks: the browser draws that one glyph in a system
font, mid-word, and nothing else fails. This is the thing that fails.

Also fails when a face's URL in fonts.css does not carry its file's content hash, because
/fonts/* is cached immutable for a year and a returning visitor would keep the old file.

Run from the brand's web/ directory after the build. Needs no secret.
Fix: `npm run fonts:subset`, rebuild, commit the fonts + fonts.css + coverage file together.
"""
import hashlib
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from locale_fonts import TRACKED, load_plan, page_texts  # noqa: E402


def main():
    plan = load_plan()
    errors = 0
    css = open(plan['css'], encoding='utf-8').read()
    stamped = dict(re.findall(r"url\('/fonts/([^'?]+)\?v=([0-9a-f]+)'\)", css))
    for face in plan['faces']:
        out = face['out']
        if out not in stamped:
            errors += 1
            print(f"ERROR {plan['css']} has no versioned url('/fonts/{out}?v=…')")
            continue
        real = hashlib.sha1(open(os.path.join(plan['out_dir'], out), 'rb').read()).hexdigest()[:8]
        if real != stamped[out]:
            errors += 1
            print(f'ERROR fonts.css says {out}?v={stamped[out]} but the file hashes to {real}')

    coverage = json.load(open(plan['coverage'], encoding='utf-8'))
    for face in plan['faces']:
        scan = face.get('scan')
        if not scan:
            continue
        loc = face['locale']
        have = set(coverage.get(loc, ''))
        pages = 0
        for path, text in page_texts(plan['dist'], loc):
            pages += 1
            missing = sorted({c for c in text if TRACKED[scan](ord(c)) and c not in have})
            if missing:
                errors += 1
                print(f"ERROR {path} uses {len(missing)} character(s) the {loc} font lacks: {''.join(missing[:30])}")
        print(f'check-fonts — {loc}: {pages} page(s), {len(have)} covered character(s)')
    if errors:
        print('→ npm run fonts:subset, rebuild, commit the fonts, fonts.css and the coverage file together')
    sys.exit(1 if errors else 0)


if __name__ == '__main__':
    main()
