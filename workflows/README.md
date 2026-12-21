# Fluxos de trabalho

Um fluxo encadeia várias [skills](../skills/README.md) e [papéis](../agents/README.md) do pedido até a entrega.

| Fluxo | Quando |
|---|---|
| [Desenvolvimento](desenvolvimento.md) | Funcionalidade ou melhoria |
| [Testes](testes.md) | Verificar uma mudança ou um projeto inteiro |
| [Debugging](debugging.md) | Falha relatada |
| [Build Android](build-android.md) | APK ou AAB |
| [Build Geode](build-geode.md) | Mod de Geometry Dash |
| [Release](release.md) | Publicar uma versão |
| [Recuperação](recuperacao.md) | Projeto parado, ambiente perdido, fonte sumida |

Todos têm **pontos de parada**: condições em que o agente deixa de avançar e pergunta ao dono. Fora deles, siga sem pedir confirmação a cada passo.

Os fluxos do GitHub Actions são outra coisa: ficam em `.github/workflows/` e estão descritos em [CI/CD](../knowledge/qualidade/ci-cd.md).
