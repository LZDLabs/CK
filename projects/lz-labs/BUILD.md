# Build do portal LZ Labs

```bash
npm ci
npm run lint
npm run build
npm start          # serve o build em http://localhost:3000
```

Resultado em 21/12/2026: instalação, lint e build **passaram**.

## Acrescentar um projeto

1. Inclua um objeto em `src/data/projects.ts`, com `slug` único em minúsculas.
2. Situações aceitas: `Em desenvolvimento`, `Ativo`, `Beta` e `Arquivado`.
3. Rode lint e build e abra `/projetos/SLUG`.

Não divulgue endereço de backend, repositório privado nem data não confirmada pelo dono.

## Publicar

A Vercel detecta Next.js sem configuração. Qualquer servidor Node também serve, com `npm run build && npm start`. A publicação é ação externa: peça autorização. A hospedagem atual não foi verificada aqui.
