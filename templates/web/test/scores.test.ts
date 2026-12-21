import { afterEach, expect, test, vi } from 'vitest';
import { fetchScores, parseScores } from '../src/scores';

afterEach(() => vi.unstubAllGlobals());

test('aceita e filtra campos extras', () => {
  expect(parseScores({ scores: [{ player: 'Ana', points: 5, extra: true }] })).toEqual([{ player: 'Ana', points: 5 }]);
});

test.each([null, [], {}, { scores: 'x' }, { scores: [{ player: 1, points: 2 }] }])('recusa %j', (data) => {
  expect(() => parseScores(data)).toThrow(TypeError);
});

test('erro HTTP vira exceção', async () => {
  vi.stubGlobal('fetch', async () => new Response('{}', { status: 503 }));
  await expect(fetchScores('http://api.test')).rejects.toThrow('HTTP 503');
});
