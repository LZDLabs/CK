# Ambiente do GeoBR Mod

Linux x86_64 para Android64. Siga [Geode](../../environment/geode/README.md) e instale o SDK da versão da branch:

```bash
scripts/install/linux.sh --all
scripts/install/android-sdk.sh --ndk
scripts/install/geode.sh --version 6.0.0 --dir "$HOME/geode/6.0.0"   # GD 2.2091
scripts/install/geode.sh --version 5.9.0 --dir "$HOME/geode/5.9.0"   # GD 2.2081
```

| Branch | Geode | NDK | Situação aqui |
|---|---|---|---|
| `gd2209-natal` | 6.0.0 | r29 | Compilado para Android64 em 21/12/2026 |
| `main` | 5.9.0 | r28c, segundo o repositório | Não compilado aqui |

O projeto traz `src/compat/NdkStdCompat.hpp`, um remendo para compilar com o NDK r28. Com o r29 ele não é necessário.

**Windows:** `tools/build_win64.sh` usa clang-cl 19 e xwin em Linux. Não foi executado aqui.

**Para testar no jogo:** aparelho Android ARM64 com Geometry Dash comprado, o launcher do Geode e uma conta de teste.

**Credenciais:** o cliente usa apenas a chave pública do Supabase. Chaves de servidor e webhooks ficam nos segredos do GitHub e do Supabase, nunca no código.
