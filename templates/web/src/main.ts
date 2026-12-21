import { fetchScores } from './scores';

const status = document.querySelector<HTMLParagraphElement>('#status')!;
const list = document.querySelector<HTMLOListElement>('#scores')!;

try {
  const scores = await fetchScores(import.meta.env.VITE_API_URL ?? 'http://localhost:3000');
  list.replaceChildren(...scores.map(({ player, points }) => {
    const item = document.createElement('li');
    // textContent, nunca innerHTML: o nome vem de outro usuário.
    item.textContent = `${player}: ${points.toLocaleString('pt-BR')}`;
    return item;
  }));
  status.textContent = scores.length ? '' : 'Ninguém pontuou ainda.';
} catch (error) {
  console.error(error);
  status.textContent = 'Não foi possível carregar o ranking. Recarregue a página para tentar de novo.';
}
