# Desenvolvimento mobile (Android)

Projeto base: [template Android](../../templates/android-kotlin/app/build.gradle.kts). Builds: [workflow de APK e AAB](../../workflows/build-android.md).

## Conceitos

- **O sistema mata seu processo** quando quer. O que importa vai para disco ou `SavedStateHandle`, não para memória.
- **Ciclo de vida**: girar a tela recria a `Activity`. Pause áudio, sensores e laço de jogo em `onPause`.
- **`minSdk`** (mais antigo aceito), **`targetSdk`** (comportamento que você testou), **`compileSdk`** (APIs visíveis). A Play sobe o `targetSdk` mínimo todo ano.
- **APK × AAB**: APK instala direto; AAB é enviado à Play, que gera APKs por aparelho.
- **Assinatura**: com o Play App Signing, você assina com a chave de **upload** e o Google com a chave do app. Fora da loja, perder a chave impede atualizar.
- **`versionCode`** só sobe, e cada envio usa um novo.

## Exemplo

Regra de negócio sem dependência do Android, testável na JVM. Aqui, o controle de frequência de anúncio:

```kotlin run
/** Libera um anúncio a cada N eventos, com intervalo mínimo. O relógio entra por parâmetro. */
class AdPacer(private val every: Int, private val minGapMs: Long) {
    private var count = 0
    private var lastShownMs: Long? = null

    init { require(every > 0 && minGapMs >= 0) }

    fun onEvent(nowMs: Long): Boolean {
        count++
        if (count < every) return false
        val last = lastShownMs
        if (last != null && nowMs - last < minGapMs) return false // mantém a contagem: tenta no próximo
        count = 0
        lastShownMs = nowMs
        return true
    }
}

fun main() {
    val pacer = AdPacer(every = 3, minGapMs = 60_000)
    val shown = listOf(0L, 1, 2, 3, 4, 5, 60_002, 60_003).map(pacer::onEvent)
    check(shown == listOf(false, false, true, false, false, false, true, false)) { shown }
}
```

Comandos de aparelho que resolvem a maioria dos problemas:

```bash
adb install -r app-debug.apk
adb logcat --pid="$(adb shell pidof -s dev.lzlabs.template)"
adb logcat -b crash -d                              # últimos crashes, inclusive nativos
adb shell am kill dev.lzlabs.template               # simula morte pelo sistema (app em segundo plano)
adb shell dumpsys gfxinfo dev.lzlabs.template       # quadros lentos
```

## Padrões recomendados

- Camadas: UI (Compose ou Views) → `ViewModel` com `StateFlow` → repositório.
- `WorkManager` para trabalho adiável garantido; serviço em primeiro plano só quando o usuário percebe a tarefa.
- Teste o **release** com R8 antes de publicar: o debug esconde classes removidas.
- WebView: sirva arquivos com `WebViewAssetLoader`, mantenha `allowFileAccess` desligado e exponha o mínimo por `@JavascriptInterface`.
- Compras: valide o token no servidor e confirme (`acknowledge`) em até 3 dias, ou o Google reembolsa.
- AdMob: IDs de **teste** no desenvolvimento, e consentimento (UMP) antes de carregar anúncio onde a lei exige.
- Publicação em etapas: teste interno → fechado → produção com porcentagem, acompanhando o Android vitals.

## Erros comuns

- Rede ou disco na thread principal: ANR depois de 5 s sem resposta.
- Guardar segredo no APK: qualquer um extrai. O que o app sabe, o usuário sabe.
- `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: a assinatura mudou. Desinstale (perde dados) ou assine com a mesma chave.
- Biblioteca nativa sem alinhamento de 16 KB, exigido pela Play para apps que miram Android 15 ou superior.
- Pedir permissão na abertura, sem contexto.
- Confundir `applicationId` (permanente) com `namespace` (interno).

## Limitações

Emulador não reproduz desempenho, toque múltiplo real nem mudanças dos fabricantes. Neste ambiente não há `/dev/kvm` nem aparelho: os APKs foram compilados e validados na estrutura, **não executados**.

## Referências

- [Guia de arquitetura](https://developer.android.com/topic/architecture) · [Requisito de API da Play](https://developer.android.com/google/play/requirements/target-sdk) · [Assinatura](https://developer.android.com/studio/publish/app-signing)
- [Play Billing](https://developer.android.com/google/play/billing) · [AdMob](https://developers.google.com/admob/android/quick-start) · [Páginas de 16 KB](https://developer.android.com/guide/practices/page-sizes)
