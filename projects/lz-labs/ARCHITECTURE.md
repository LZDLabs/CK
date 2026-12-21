# Arquitetura do portal LZ Labs

```text
src/data/projects.ts ──► src/app/page.tsx                    início
                    ├──► src/app/projetos/page.tsx           catálogo
                    └──► src/app/projetos/[slug]/page.tsx    detalhe
src/components/   Header, Footer, Logo, ProjectCard, StatusBadge
```

## Decisões a preservar

- **Dados em um arquivo tipado.** Acrescentar um projeto não exige tocar em telas, e o TypeScript acusa campo faltando.
- **Componentes de servidor por padrão.** Só use `"use client"` onde há interação.
- **`cacheComponents` ligado** no `next.config.ts`: dado dinâmico precisa de `Suspense` ou de `"use cache"`.
- **URL base** definida para metadados e compartilhamento.

## Quando trocar o arquivo por um banco

Quando alguém que não programa precisar publicar ou quando houver conteúdo que muda várias vezes por dia. Antes disso, um banco só acrescenta custo e falhas.
