# Dependências do PulseBreak

## Web

| Pacote | Versão | Uso |
|---|---|---|
| `@supabase/supabase-js` | 2.117.3 | Cliente do backend |
| `preact` | 10.29.8 | Interface |
| `esbuild` | 0.28.2 | Build |
| `typescript` | 5.9.3 | Tipos |
| `vitest` | 3.2.7 | Testes |

## Android

| Componente | Versão |
|---|---|
| Android Gradle Plugin | 8.13.0 |
| Google Mobile Ads | 24.4.0 |
| User Messaging Platform | 3.2.0 |
| Play Billing | 8.0.0 |

## Atenção

- `vitest` 3.2.7 aparece com alerta crítico no `npm audit`, vindo de dependências de desenvolvimento. Não vai para o aplicativo. O template web deste repositório usa a 5.1.2 sem alertas; migrar é uma mudança de versão maior e pede rodar a suíte inteira.
- Subir AdMob ou Billing exige ler o guia de migração e testar em aparelho.
- Músicas e fontes têm regras próprias: leia `docs/ASSETS-E-LICENCAS.md` e `docs/NEWGROUNDS-E-COPYRIGHT.md` antes de incluir conteúdo.
