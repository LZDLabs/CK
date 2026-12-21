# Dependências do portal LZ Labs

| Pacote | Versão |
|---|---|
| `next` | 16.5.0 |
| `react`, `react-dom` | 19.3.1 |
| `tailwindcss`, `@tailwindcss/turbopack` | 4.3.3 |
| `typescript` | ^5 |
| `eslint` | ^10 |
| `eslint-config-next` | 16.5.0 |

O `package-lock.json` está versionado: use `npm ci`. Mantenha `next` e `eslint-config-next` na mesma versão, e `react` igual a `react-dom`.

Para subir de versão, use `npx @next/codemod@latest upgrade`, leia as notas e rode lint e build. Correções de segurança do Next.js merecem prioridade, pois o site é público.

Referências: [Next.js](https://nextjs.org/docs), [Tailwind CSS](https://tailwindcss.com/docs), [React](https://react.dev/).
