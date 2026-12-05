import test from 'node:test';
import assert from 'node:assert/strict';
import {format, isValid, createAllocator} from './chronover.mjs';
import {readFileSync, existsSync} from 'node:fs';

test('UTC conversion, precision, and year boundaries', () => {
  assert.equal(format(new Date('2026-12-04T18:45:53.009-06:00')), '2026.12.05.00.45.53.009');
  assert.equal(format(new Date('0001-01-01T00:00:00.000Z')), '0001.01.01.00.00.00.000');
  assert.throws(() => format(new Date('0000-01-01T00:00:00Z')));
  assert.throws(() => format(new Date(NaN)));
  assert.throws(() => format(new Date('+010000-01-01T00:00:00Z')));
});
test('validates calendar dates, leap years, ranges, and exact syntax', () => {
  for (const value of ['2024.02.29.00.00.00.000','2000.02.29.23.59.59.999','0001.01.01.00.00.00.000','9999.12.31.23.59.59.999']) assert.ok(isValid(value), value);
  for (const value of ['1900.02.29.00.00.00.000','2026.02.29.00.00.00.000','0000.01.01.00.00.00.000','2026.04.31.00.00.00.000','2026.12.05.24.00.00.000','2026.12.05.00.60.00.000','2026.12.05.00.00.60.000','2026.2.05.00.00.00.000','2026.12.05.00.00.00.000\n','v2026.12.05.00.00.00.000','2026.12.05.00.00.00.000Z',null]) assert.equal(isValid(value), false, String(value));
});
test('lexical ordering agrees with UTC time across rollover boundaries', () => {
  const dates = ['2027-01-01T00:00:00.000Z','2026-12-31T23:59:59.999Z','2026-01-01T00:00:00.009Z','2026-01-01T00:00:00.123Z'].map(v => new Date(v));
  assert.deepEqual(dates.map(format).sort(), dates.sort((a,b) => a-b).map(format));
});
test('allocator rejects collisions and clock rollback without advancing its state', () => {
  const allocate = createAllocator('2026.12.05.00.00.00.001');
  assert.throws(() => allocate(new Date('2026-12-05T00:00:00.001Z')));
  assert.throws(() => allocate(new Date('2026-12-04T00:00:00.000Z')));
  assert.equal(allocate(new Date('2026-12-05T00:00:00.002Z')), '2026.12.05.00.00.00.002');
});
test('published full specification matches normative README', () => {
  assert.equal(readFileSync('dist/llms-full.txt','utf8'), readFileSync('README.md','utf8'));
});
test('structured data parses and locally referenced assets exist', () => {
  const html = readFileSync('dist/index.html', 'utf8');
  const data = JSON.parse(html.match(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/)[1]);
  assert.equal(data['@graph'][1].mainEntity.length, 4);
  for (const file of ['favicon.svg','favicon.png','apple-touch-icon.png','og.png','llms.txt','llms-full.txt','robots.txt','sitemap.xml']) assert.ok(existsSync(`dist/${file}`), file);
});
