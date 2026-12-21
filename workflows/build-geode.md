# Fluxo de build Geode

```text
versão do GD → SDK certo → build → verificação → aparelho → pacote publicado
```

1. Defina a versão do Geometry Dash e a branch correspondente.
2. `scripts/doctor.sh --profile geode`, com `GEODE_SDK` na versão do `mod.json`.
3. Rode os testes de host (física, junção, rotas, texto).
4. Compile pela skill [compilar-geode](../skills/compilar-geode/SKILL.md), companheiro primeiro.
5. Confira `verify-artifact.sh`: ID, versão, arquitetura e hash.
6. Copie para o aparelho e siga o roteiro manual. No GeoBR: [testes](../projects/geobr-mod/TESTING.md).
7. **Envie o commit e a tag ao remoto antes de publicar.**
8. Atualize a lista de versões com o SHA-256 do arquivo final.

## Sem computador

Envie a branch; o workflow [Builds Android e Geode](../.github/workflows/mobile-builds.yml) compila o template. Para o GeoBR, falta criar um workflow igual no repositório dele.

## Pontos de parada

- A versão publicada é mais nova que a fonte disponível. É o caso atual da linha 2.2091.
- Publicação no canal de atualização, que chega sozinha aos jogadores.
- Envio ao índice oficial, por causa da política sobre código gerado por IA.
