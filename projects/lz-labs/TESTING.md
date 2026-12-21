# Testes do portal LZ Labs

Não há testes automatizados. Em 21/12/2026 foram executados lint e build, ambos com sucesso; a aparência no navegador **não foi conferida**.

## Verificação manual

1. Início, catálogo e detalhe em 360 px, 768 px e 1.280 px.
2. Endereço inexistente mostra a página de erro própria.
3. Navegação só com teclado, com foco visível.
4. Contraste do texto roxo sobre preto: mínimo de 4,5:1.
5. Título, descrição e imagem ao compartilhar o link.
6. Lighthouse no build de produção.

## Automatização que compensa

Um teste de dados, que confere `slug` único e links HTTPS, e um teste Playwright que abre as três páginas sem erro no console. O restante o TypeScript e o build já cobrem.
