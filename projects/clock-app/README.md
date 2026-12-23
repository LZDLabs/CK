# LZ Clock

Aplicativo Android de relógio com mostrador analógico, horário digital, data e fuso local. Também inclui cronômetro e temporizador com atalhos de um, cinco e dez minutos.

## Requisitos

- JDK 21 para executar o build.
- Android SDK 36 e Build Tools 36.0.0.
- Android Gradle Plugin 8.13.0 e Gradle 8.14.3, gerenciados pelo wrapper.

## Compilar

Na pasta do projeto:

    ./gradlew --no-daemon testDebugUnitTest lint assembleDebug

O APK de depuração fica em app/build/outputs/apk/debug/app-debug.apk. O workflow do GitHub Actions executa os testes, o lint e a compilação, e publica o APK como artefato de CI.

## Funcionalidades

O relógio atualiza automaticamente usando o horário do aparelho. A preferência entre 12 e 24 horas fica salva localmente. Cronômetro e temporizador usam tempo monotônico para não serem afetados por mudanças manuais no relógio do sistema.

O app não solicita acesso à internet, localização, contatos ou alarmes exatos. O temporizador atualiza enquanto o app está em primeiro plano e não promete tocar quando o processo é encerrado pelo Android.
