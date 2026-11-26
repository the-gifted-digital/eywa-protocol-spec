# -*- coding: utf-8 -*-
"""Shared by subset-locale-fonts.py and check-fonts.py: the brand's font plan + page text scan.

A brand declares its self-hosted locale fonts in web/src/data/locale-fonts.json (see
locale-fonts.example.json beside this file). Paths in it are relative to the web/ directory,
which is the working directory both scripts run from.
"""
import json
import os
import re
import sys

PLAN = 'src/data/locale-fonts.json'


def rng(*pairs):
    out = set()
    for a, b in pairs:
        out.update(range(a, b + 1))
    return out


# Named code-point sets a face can combine in its "ranges".
RANGES = {
    'LATIN': rng((0x20, 0x7E), (0xA0, 0xFF), (0x2010, 0x2027), (0x2030, 0x203A))
             | {0x20AC, 0x2122, 0x2190, 0x2192, 0x2212, 0x2726},
    'CYRILLIC': rng((0x0400, 0x04FF), (0x0500, 0x052F)) | {0x2116},
    'ARABIC': rng((0x0600, 0x06FF), (0x0750, 0x077F), (0xFB50, 0xFDFF), (0xFE70, 0xFEFF))
              | {0x200C, 0x200D, 0x200E, 0x200F, 0x25CC},
    'MYANMAR': rng((0x1000, 0x109F), (0xA9E0, 0xA9FF), (0xAA60, 0xAA7F)) | {0x200C, 0x200D, 0x25CC},
    'JA_BASE': rng((0x3000, 0x303F), (0x3040, 0x30FF), (0xFF01, 0xFF5E)),
    'KO_BASE': rng((0x3130, 0x318F), (0x3000, 0x303F)),
    'ZH_BASE': rng((0x3000, 0x303F), (0xFF01, 0xFF5E)),
}

# Characters a page can use that a subset might lack — the ones a "scan" face is sized to.
TRACKED = {
    'cjk': lambda c: 0x3400 <= c <= 0x9FFF or 0xF900 <= c <= 0xFAFF,
    'hangul': lambda c: 0xAC00 <= c <= 0xD7A3,
}


def load_plan():
    if not os.path.exists(PLAN):
        sys.exit(f'{PLAN} missing — run from the brand web/ directory; '
                 f'copy locale-fonts.example.json from eywa-protocol-spec/scripts/i18n-gates/')
    plan = json.load(open(PLAN, encoding='utf-8'))
    for f in plan['faces']:
        bad = [r for r in f['ranges'] if r not in RANGES]
        if bad:
            sys.exit(f"{PLAN}: face {f['out']} names unknown range(s) {bad}; known: {sorted(RANGES)}")
        if f.get('scan') and f['scan'] not in TRACKED:
            sys.exit(f"{PLAN}: face {f['out']} scan {f['scan']!r}; known: {sorted(TRACKED)}")
    return plan


_ROBOTS = re.compile(r'<meta name="robots" content="[^"]*noindex')


def page_texts(dist, locale):
    """(file, text) for every indexable page under dist/<locale>/; text includes attributes
    that render or are read aloud. Skeleton/preview pages (noindex) are skipped."""
    root = os.path.join(dist, locale)
    if not os.path.isdir(root):
        sys.exit(f'{root} missing — build first. A gate that cannot run is not a gate that passed.')
    for d, _, files in os.walk(root):
        if 'index.html' not in files:
            continue
        p = os.path.join(d, 'index.html')
        html = open(p, encoding='utf-8').read()
        if _ROBOTS.search(html[:6000]):
            continue
        body = re.sub(r'<(script|style)\b.*?</\1>', ' ', html, flags=re.S)
        text = re.sub(r'<[^>]+>', ' ', body)
        text += ' '.join(re.findall(r'(?:alt|title|aria-label|placeholder|content)="([^"]*)"', body))
        yield p, text
