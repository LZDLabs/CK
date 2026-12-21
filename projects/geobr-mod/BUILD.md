# Build do GeoBR Mod

## Android64, linha 2.2091

Resultado em 21/12/2026: **compilado**, pacote de 6,9 MB, ELF AArch64 conferido. Não executado no jogo.

```bash
git clone --branch gd2209-natal https://github.com/LZDLabs/GeoBrGDPS.git
export GEODE_SDK="$HOME/geode/6.0.0"

# 1. companheiro (fonte na pasta gdps-core/)
build-system/geode.sh GeoBrGDPS/gdps-core --out build/gdps
# 2. mod principal
build-system/geode.sh GeoBrGDPS --out build/geobr --dep build/gdps/geobr.gdps.geode -- -DFMT_MODULE=OFF
build-system/verify-artifact.sh build/geobr/geobr.geobrmod.geode
```

Sem o jogo instalado, o CLI falha com `No current profile found`. O teste foi feito numa **cópia** em que `setup_geode_mod` recebeu `EXTERNALS geobr.gdps:1.0.3`; o repositório original não tem essa mudança. Confira também no `CMakeLists.txt` qual pasta contém o `mod.json` da linha 2.2091.

## Alternativa do próprio projeto

`tools/build_android64.sh` e `tools/build_win64.sh`, com instruções no README de lá.

## Antes de publicar

1. O commit exato está no remoto. **Foi o que faltou na 1.17.11.**
2. Versão igual em `mod.json` e no changelog.
3. Verificadores Python de `tests/` e testes C++ rodados.
4. Instalado em aparelho e roteiro de `BETA_TESTING.md` seguido.
5. SHA-256 no `latest.json` igual ao do arquivo publicado, na lista da versão certa do GD.

Publicar atualiza jogadores automaticamente: exige autorização do dono.
