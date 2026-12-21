export interface Score { player: string; points: number }

/** O JSON da rede é `unknown` até ser conferido: `as Score[]` só calaria o compilador. */
export function parseScores(data: unknown): Score[] {
  if (typeof data !== 'object' || data === null || !('scores' in data) || !Array.isArray(data.scores)) {
    throw new TypeError('resposta sem a lista "scores"');
  }
  return data.scores.map((item: unknown, index) => {
    if (typeof item === 'object' && item !== null && 'player' in item && 'points' in item
      && typeof item.player === 'string' && typeof item.points === 'number') {
      return { player: item.player, points: item.points };
    }
    throw new TypeError(`pontuação inválida na posição ${index}`);
  });
}

export async function fetchScores(baseUrl: string, signal?: AbortSignal): Promise<Score[]> {
  const timeout = AbortSignal.timeout(8000);
  const response = await fetch(new URL('/scores', baseUrl), {
    signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
  });
  // fetch só rejeita em falha de rede; 404 e 500 chegam aqui normalmente.
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return parseScores(await response.json());
}
