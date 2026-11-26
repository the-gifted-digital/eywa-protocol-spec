#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""check-hreflang.py — every hreflang cluster in a built site is complete and reciprocal.

Lì'fya (DR-087) SOP L5: a translated page and its source point at each other, every member
of the cluster names the same set of URLs, x-default is present, and no member is noindex.
Google drops a cluster that is not reciprocal without telling anyone; a cluster member that
says noindex is how vth's empty /en/ skeleton once outranked the Thai homepage.

Reads a built site (default ./dist) and needs no secret. Run after the build:

    python3 check-hreflang.py                 # from the brand's web/ directory
    python3 check-hreflang.py --dist path/to/dist

For every indexable page that declares hreflang alternates:
  H1  it lists itself (its canonical URL) under some hreflang
  H2  it has x-default
  H3  every alternate resolves to a built page
  H4  that page is indexable (no robots noindex)
  H5  that page declares the same alternates (same hreflang -> same URL)
  H6  no hreflang value appears twice with different URLs
Exit 1 on any finding, 2 when there is nothing to check.
"""
import argparse
import os
import re
import sys
from html.parser import HTMLParser
from urllib.parse import urlparse


class Head(HTMLParser):
    def __init__(self):
        super().__init__()
        self.canonical = None
        self.noindex = False
        self.alts = []  # (hreflang, href)

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == 'link':
            rel = (a.get('rel') or '').lower()
            if rel == 'canonical':
                self.canonical = a.get('href')
            elif rel == 'alternate' and a.get('hreflang'):
                self.alts.append((a['hreflang'].lower(), a.get('href') or ''))
        elif tag == 'meta' and (a.get('name') or '').lower() == 'robots':
            if 'noindex' in (a.get('content') or '').lower():
                self.noindex = True

    def handle_endtag(self, tag):
        if tag == 'head':
            raise StopIteration


def parse(path):
    h = Head()
    html = open(path, encoding='utf-8', errors='replace').read()
    try:
        h.feed(html[: html.find('</head>') + 7 if '</head>' in html else 200000])
    except StopIteration:
        pass
    return h


def url_path(u):
    p = urlparse(u).path or '/'
    return p if p.endswith('/') or '.' in p.rsplit('/', 1)[-1] else p + '/'


def self_test():
    """Build a three-page fake site, break it four ways, expect each break to be caught."""
    import subprocess, tempfile
    D = 'https://x.test'
    def page(lang_urls, canonical, noindex=False):
        tags = ''.join(f'<link rel="alternate" hreflang="{l}" href="{D}{u}">' for l, u in lang_urls)
        robots = '<meta name="robots" content="noindex">' if noindex else ''
        return f'<html><head><link rel="canonical" href="{D}{canonical}">{robots}{tags}</head><body></body></html>'
    full = [('th', '/a/'), ('en', '/en/a/'), ('x-default', '/a/')]
    cases = {
        'ok': ({'/a/': page(full, '/a/'), '/en/a/': page(full, '/en/a/')}, 0, None),
        'not reciprocal': ({'/a/': page(full, '/a/'), '/en/a/': page(full[:1] + full[2:], '/en/a/')}, 1, 'H5'),
        'noindex member': ({'/a/': page(full, '/a/'), '/en/a/': page(full, '/en/a/', True)}, 1, 'H4'),
        'no x-default': ({'/a/': page(full[:2], '/a/'), '/en/a/': page(full[:2], '/en/a/')}, 1, 'H2'),
        'missing page': ({'/a/': page(full, '/a/')}, 1, 'H3'),
    }
    bad = 0
    for name, (site, want, code) in cases.items():
        with tempfile.TemporaryDirectory(dir=os.environ.get('TMPDIR')) as d:
            for p, html in site.items():
                os.makedirs(d + p, exist_ok=True)
                open(d + p + 'index.html', 'w').write(html)
            r = subprocess.run([sys.executable, __file__, '--dist', d], capture_output=True, text=True)
            ok = r.returncode == want and (code is None or code in r.stdout)
            bad += not ok
            print(('ok  ' if ok else 'FAIL'), name, r.returncode)
    sys.exit(1 if bad else 0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--dist', default='dist')
    ap.add_argument('--self-test', action='store_true')
    args = ap.parse_args()
    if args.self_test:
        self_test()
    if not os.path.isdir(args.dist):
        sys.exit(f'check-hreflang: {args.dist} missing — build first. A gate that cannot run is not a gate that passed.')

    pages = {}  # url path -> Head
    for root, _, files in os.walk(args.dist):
        if 'index.html' in files:
            rel = os.path.relpath(root, args.dist)
            p = '/' if rel == '.' else '/' + rel.replace(os.sep, '/') + '/'
            pages[p] = parse(os.path.join(root, 'index.html'))

    errors, clusters, checked = [], set(), 0
    for p, h in sorted(pages.items()):
        if h.noindex or not h.alts:
            continue
        langs = {}
        for lang, href in h.alts:
            if lang in langs and langs[lang] != href:
                errors.append(f'H6 {p}: hreflang {lang} -> {langs[lang]} and {href}')
            langs[lang] = href
        real = {l: u for l, u in langs.items() if l != 'x-default'}
        if len(real) < 2:
            continue  # a page alone in its language declares no cluster
        checked += 1
        clusters.add(frozenset(real.items()))
        if h.canonical not in real.values():
            errors.append(f'H1 {p}: canonical {h.canonical} is not among its own alternates')
        if 'x-default' not in langs:
            errors.append(f'H2 {p}: no x-default')
        for lang, href in real.items():
            q = url_path(href)
            other = pages.get(q)
            if other is None:
                errors.append(f'H3 {p}: {lang} -> {href} is not a built page')
                continue
            if other.noindex:
                errors.append(f'H4 {p}: {lang} -> {href} is noindex')
                continue
            back = {l: u for l, u in other.alts}
            if back != langs:
                missing = sorted(set(langs.items()) - set(back.items()))
                extra = sorted(set(back.items()) - set(langs.items()))
                errors.append(f'H5 {p} <-> {q}: alternates differ; missing on {q}: {missing[:3]} extra: {extra[:3]}')

    if not checked:
        print('check-hreflang: no indexable page declares a multi-language cluster — nothing to check')
        sys.exit(0 if pages else 2)
    seen = set()
    for e in errors:
        if e not in seen:
            seen.add(e)
            print('ERROR', e)
    print(f'check-hreflang: {checked} page(s) in {len(clusters)} cluster(s), {len(seen)} finding(s)')
    sys.exit(1 if seen else 0)


if __name__ == '__main__':
    main()
