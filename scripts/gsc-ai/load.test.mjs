// node --test scripts/gsc-ai/
import test from 'node:test';
import assert from 'node:assert/strict';
import { parseArgs, toRows, fetchAll, FIRST_DAY } from './load.mjs';

test('default range is the last 10 loadable days', () => {
  const o = parseArgs(['--brand', 'b1'], '2026-12-23');
  assert.deepEqual([o.from, o.to], ['2026-12-11', '2026-12-20']);
});
test('range is clamped to the first day Google has', () => {
  assert.equal(parseArgs(['--all', '--from', '2025-01-01'], '2026-12-23').from, FIRST_DAY);
});
test('bad arguments are refused', () => {
  for (const a of [[], ['--all', '--brand', 'x'], ['--brand'], ['--brand', '--dry-run'], ['--all', '--dryrun'],
    ['--all', '--from', '2026-02-31'], ['--all', '--from', '2026-12-10', '--to', '2026-12-01']]) {
    assert.throws(() => parseArgs(a, '2026-12-23'), undefined, a.join(' '));
  }
});
const row = (keys, clicks, impressions) => ({ keys, clicks, impressions, ctr: 0.1 });
const at = (dimension, ai, overall) => toRows(ai, overall, { brand: 'b1', searchType: 'web', dimension });
test('API rows match the table constraints', () => {
  assert.equal(at('total', [row(['2026-12-01'], 1, 9)], [])[0].dim_value, '');
  assert.equal(at('device', [row(['2026-12-01', 'MOBILE'], 1, 9)], [])[0].dim_value, 'mobile');
  const [p] = at('page', [row(['2026-12-01', 'https://b1.test/A/'], 1, 9)], []);
  assert.deepEqual([p.dim_value, p.period_start, p.period_end, p.source, p.overall_clicks], ['https://b1.test/A/', '2026-12-01', '2026-12-01', 'api', null]);
  assert.ok(!('ctr' in p));                       // generated column: sending it would be an error
});
test('AI and overall are paired by day and value; no AI = zeros', () => {
  const rows = at('page', [row(['2026-12-01', 'u1'], 2, 20)],
    [row(['2026-12-01', 'u1'], 5, 50), row(['2026-12-02', 'u1'], 3, 30), row(['2026-12-01', 'u2'], 1, 10)]);
  assert.deepEqual(rows.map((r) => [r.period_start, r.dim_value, r.clicks, r.impressions, r.overall_clicks, r.overall_impressions]),
    [['2026-12-01', 'u1', 2, 20, 5, 50], ['2026-12-02', 'u1', 0, 0, 3, 30], ['2026-12-01', 'u2', 0, 0, 1, 10]]);
});
test('fetchAll pages until a short page', async () => {
  const starts = [];
  const rows = await fetchAll(async (b) => { starts.push(b.startRow); return Array(b.startRow ? 5 : 25000).fill(0); }, {});
  assert.deepEqual([starts, rows.length], [[0, 25000], 25005]);
});
