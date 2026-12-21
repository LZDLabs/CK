# Ambiente do Knockout

| Ferramenta | Versão |
|---|---|
| Godot e *export templates* | **4.4.1**, os dois iguais |
| Android SDK | build-tools 34 segundo o projeto; 36.0.0 usado no teste |
| JDK | 17 ou superior |
| Docker | Opcional, para o servidor |

```bash
scripts/install/godot.sh --templates
scripts/install/linux.sh --jdk
scripts/install/android-sdk.sh
scripts/doctor.sh --profile godot
```

Para exportar APK, informe ao Godot o caminho do SDK e do Java nas configurações do editor (Exportar > Android).

## Variáveis do servidor

`KNOCKOUT_PORT` (7777/UDP), `KNOCKOUT_MODE`, `KNOCKOUT_SIZE`, `KNOCKOUT_LOBBY_WAIT`, `KNOCKOUT_SERVER_ID` e `KNOCKOUT_SERVER_KEY`. A chave é segredo: fica no ambiente do servidor. O procedimento completo está em `docs/servidor.md`, no repositório privado.

A hospedagem precisa aceitar **UDP**. Plataformas que só expõem HTTP não servem.
