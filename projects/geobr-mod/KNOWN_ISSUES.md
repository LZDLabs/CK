# Problemas conhecidos do GeoBR Mod

## 1. A fonte da versão publicada não está no repositório (crítico)

O publicado para GD 2.2091 é a **1.17.11**. A versão mais nova dessa linha nas branches remotas é a **1.17.2**. Verificado em 21/12/2026.

- **Risco:** compilar a partir da branch e publicar com número maior desfaz as correções feitas entre a 1.17.3 e a 1.17.11.
- **O que fazer:** localizar a fonte no computador de quem gerou a 1.17.11 e enviá-la **antes** de qualquer mudança nessa linha.

## 2. `progression_layout.py` falha em `main`

Detalhes em [testes](TESTING.md). Situação: aberto.

## 3. Build sem o jogo exige ajuste

O `CMakeLists.txt` não declara dependências externas para ambientes sem perfil do Geode. Contorno em [build](BUILD.md).

## 4. Linhas divergentes

`main`, `gd2209-natal`, `geobr-1.18`, `geobr-tournament`, `fix/android-file-picker` e `post-natal-geode6` (revertida) divergiram. Uma correção em uma linha não chega às outras sozinha.

## 5. README desatualizado

O README do repositório ainda descreve a 1.9.0-beta. Use o `changelog.md`, o `mod.json` e o histórico.

## 6. Política do índice do Geode

O índice oficial rejeita mods com código majoritariamente gerado por IA. A distribuição própria não depende dele, mas uma submissão futura, sim. Veja [mods Geode](../../knowledge/aplicacoes/geode-mods.md).

## Lições de erros já corrigidos

- Crash no collab ao receber edição com histórico de desfazer (1.17.2).
- Ligação com mod não declarado impedia a carga no Android.
- Objeto vazio tratado como pedido pendente bloqueava toda compra.
- Ordem Z errada escondia fundos e deixava telas pretas.
