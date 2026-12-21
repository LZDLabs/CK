# Android

## SDK e NDK em Linux x86_64

```bash
scripts/install/linux.sh --jdk
scripts/install/android-sdk.sh --dir "$HOME/Android/Sdk"          # APK e AAB
scripts/install/android-sdk.sh --dir "$HOME/Android/Sdk" --ndk    # código nativo e Geode
export ANDROID_HOME="$HOME/Android/Sdk"
scripts/doctor.sh --profile android
```

O instalador baixa as ferramentas de linha de comando do Google, confere o hash e aceita a licença do SDK em seu nome: leia os [termos](https://developer.android.com/studio/terms) antes. As versões estão em [versions.env](../../toolchains/versions.env).

## Aparelho

1. Ative as opções de desenvolvedor e a depuração USB.
2. `adb devices` deve mostrar `device`. `unauthorized` significa aceitar o aviso no aparelho.
3. Sem cabo, Android 11 ou superior: `adb pair IP:PORTA` e `adb connect IP:PORTA`.
4. `adb install -r app-debug.apk`.

Emulador exige virtualização (`/dev/kvm`), que contêineres e muitas máquinas de CI não oferecem. Um agente em nuvem não alcança o celular do dono sem que ele conecte um computador.

## Termux: desenvolver no próprio celular

Serve para editar, usar Git, rodar Node, Python e scripts, e compilar C/C++ para o próprio aparelho:

```bash
pkg install git nodejs python clang cmake ninja
```

Limites: usa Bionic em vez de glibc, não tem Docker nem `sudo`, e o SDK oficial é x86_64. Para APK e mods Geode, use a CI: envie a branch e baixe o artefato do workflow [Builds Android e Geode](../../.github/workflows/mobile-builds.yml).

Este roteiro de Termux está **documentado, não testado**.

## Pastas úteis

| O quê | Onde |
|---|---|
| APK do projeto | `app/build/outputs/apk/` |
| AAB do projeto | `app/build/outputs/bundle/` |
| Mods do Geode no aparelho | `Android/media/com.geode.launcher/game/geode/mods/` |

Confirme o caminho dos mods no launcher instalado; ele pode mudar entre versões.
