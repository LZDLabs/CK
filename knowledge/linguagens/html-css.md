# HTML e CSS

Base do site da LZ Labs, do catálogo Mods.geode e da interface do PulseBreak.

## Conceitos

- **HTML semântico** é funcionalidade: `<button>` já tem foco, teclado e leitor de tela; `<div onclick>` não tem nada disso.
- **Cascata**: origem e `!important` → `@layer` → especificidade → ordem. Resolver conflito com mais `!important` só piora.
- **Layout**: Grid para duas dimensões, Flexbox para uma. `gap` substitui margens entre itens.
- **Responsivo**: comece pela tela pequena, use unidades relativas e `minmax`; *container queries* quando o componente depende do próprio espaço.
- **Pipeline de renderização**: estilo → layout → pintura → composição. Animar `transform` e `opacity` pula layout e pintura.

## Exemplo

Grade de cartões sem media query, com tema claro/escuro e movimento reduzido:

```html
<!doctype html>
<html lang="pt-BR">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Projetos</title>
<style>
  :root {
    color-scheme: light dark;
    --bg: light-dark(#fff, #14121a);
    --fg: light-dark(#1c1a22, #eeeaf6);
    --accent: light-dark(#5b2bc2, #b79bff);
  }
  *, *::before, *::after { box-sizing: border-box; }
  body { margin: 0; background: var(--bg); color: var(--fg); font: 1rem/1.5 system-ui, sans-serif; }
  .cards {
    display: grid; gap: 1rem; padding: 1rem;
    /* min(…,100%) evita rolagem lateral em telas menores que 16rem */
    grid-template-columns: repeat(auto-fill, minmax(min(16rem, 100%), 1fr));
  }
  .card { border: 1px solid; border-radius: .5rem; padding: 1rem; transition: transform .15s; }
  .card:hover { transform: translateY(-2px); }
  .card a { color: var(--accent); }
  .card a:focus-visible { outline: 3px solid var(--accent); outline-offset: 2px; }
  @media (prefers-reduced-motion: reduce) { .card { transition: none; } }
</style>
<main>
  <h1>Projetos</h1>
  <ul class="cards" style="list-style: none; margin: 0">
    <li class="card"><h2>GeoBR</h2><p>Mod para Geometry Dash.</p><a href="/projetos/geobr">Ver GeoBR</a></li>
  </ul>
</main>
```

## Padrões recomendados

- Um `<h1>` por página e níveis de título sem pular; `<label>` em todo campo.
- `width` e `height` (ou `aspect-ratio`) em imagens, para o conteúdo não pular durante o carregamento.
- Contraste mínimo de 4,5:1 em texto normal (WCAG AA) e alvo de toque de 24 px ou mais; 44–48 px é o confortável.
- `rel="noopener"` em links externos com `target="_blank"` se houver suporte a navegadores antigos.
- Em jogos e WebViews: `env(safe-area-inset-*)` com `viewport-fit=cover`, e `100dvh` em vez de `100vh` no celular.

## Erros comuns

- Tirar o `outline` sem pôr outro indicador de foco.
- `placeholder` no lugar de `<label>`.
- Altura fixa em texto: quebra com fonte ampliada ou tradução mais longa.
- `z-index: 9999`: entenda o contexto de empilhamento (`transform`, `opacity` e `position` criam um novo).
- Item de grid ou flex que não encolhe: falta `min-width: 0`.

## Limitações

E-mails e WebViews antigas aceitam só um subconjunto. `light-dark()` e *container queries* exigem navegadores de 2023–2024 em diante. Confira a compatibilidade no MDN e lembre que a WebView do Android é atualizada pela Play Store, não pelo sistema.

## Referências

- [MDN HTML](https://developer.mozilla.org/docs/Web/HTML) · [MDN CSS](https://developer.mozilla.org/docs/Web/CSS)
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [web.dev: CSS](https://web.dev/learn/css)
