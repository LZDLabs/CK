# Java e Kotlin

Kotlin é a linguagem recomendada para Android novo. O PulseBreak usa **Java** na camada nativa (WebView, AdMob, Billing), apesar de ser descrito como projeto Kotlin.

## Conceitos

- **JVM**: bytecode com coletor de lixo e JIT. No Android, o D8/R8 converte para DEX, executado pelo ART.
- **Igualdade**: em Java, `==` compara referência e `equals` compara valor. Em Kotlin, `==` é valor e `===` é referência. Quem redefine `equals` redefine `hashCode`.
- **Nulos**: Kotlin separa `String` de `String?`. Valores vindos do Java são "tipos de plataforma" e podem ser nulos sem aviso.
- **Corrotinas**: suspender não bloqueia a thread. O escopo define a vida (`viewModelScope`, `lifecycleScope`); cancelar o escopo cancela os filhos.
- **Records, sealed e pattern matching** (Java 17 a 21) cobrem o que `data class`, `sealed` e `when` fazem em Kotlin.

## Exemplo

Resultado modelado com tipos selados. Em Kotlin:

```kotlin run
sealed interface Purchase {
    data class Done(val sku: String, val balance: Int) : Purchase
    data class Rejected(val reason: String) : Purchase
}

class Wallet(balance: Int) {
    var balance = balance
        private set

    // Regras de negócio devolvem um resultado; exceção fica para erro de programação.
    fun buy(sku: String, price: Int): Purchase {
        require(price > 0) { "preço inválido" }
        if (price > balance) return Purchase.Rejected("faltam ${price - balance} tokens")
        balance -= price
        return Purchase.Done(sku, balance)
    }
}

fun describe(p: Purchase) = when (p) { // sem else: um caso novo quebra a compilação aqui
    is Purchase.Done -> "${p.sku} comprado, saldo ${p.balance}"
    is Purchase.Rejected -> p.reason
}

fun main() {
    val wallet = Wallet(100)
    check(describe(wallet.buy("skin", 70)) == "skin comprado, saldo 30")
    check(describe(wallet.buy("skin", 70)) == "faltam 40 tokens")
    check(runCatching { wallet.buy("x", -5) }.exceptionOrNull() is IllegalArgumentException)
    check(wallet.balance == 30)
}
```

Em Java 21:

```java run
import java.util.*;
import java.util.stream.*;

public class Main {
    sealed interface Event permits Win, Loss {}
    record Win(String player, int points) implements Event {}
    record Loss(String player) implements Event {}

    static int points(Event e) {
        return switch (e) { // exaustivo por causa do sealed
            case Win(var player, var points) -> points;
            case Loss l -> 0;
        };
    }
    static String player(Event e) {
        return switch (e) { case Win w -> w.player(); case Loss l -> l.player(); };
    }

    public static void main(String[] args) {
        var events = List.of(new Win("ana", 5), new Loss("bia"), new Win("ana", 7));
        // TreeMap: ordem previsível, ao contrário do HashMap.
        Map<String, Integer> total = events.stream().collect(
            Collectors.groupingBy(Main::player, TreeMap::new, Collectors.summingInt(Main::points)));
        if (!total.toString().equals("{ana=12, bia=0}")) throw new AssertionError(total);
        if (!new Win("x", 1).equals(new Win("x", 1))) throw new AssertionError("record compara por valor");
    }
}
```

## Padrões recomendados

- `val` e coleções somente leitura por padrão; `lateinit` só quando o framework obriga.
- `use {}` (Kotlin) ou try-with-resources (Java) para fechar arquivos e cursores.
- Injete relógio, dispatcher e rede pelo construtor: o teste roda na JVM, sem emulador. Exemplo em [ComboCounter.kt](../../templates/android-kotlin/app/src/main/kotlin/dev/lzlabs/template/ComboCounter.kt).
- Dinheiro em `Long` (centavos) ou `BigDecimal("0.10")`, nunca `double`.
- Pool de threads com fila limitada; em Java 21, threads virtuais para I/O bloqueante.

## Erros comuns

- `!!` espalhado: troca erro de compilação por crash. Use `?:`, `?.let` ou `requireNotNull` com mensagem.
- `GlobalScope.launch`: vaza e ignora o ciclo de vida.
- `catch (e: Exception)` em corrotina engole `CancellationException`; relance-a.
- Guardar `Activity` em objeto estático: vazamento de memória.
- Classes usadas só por reflexão somem com o R8. Declare regras `-keep` e teste o build **release**.

## Limitações

Kotlin compila mais devagar que Java. Records e APIs novas no Android dependem de *desugaring* e do `minSdk`. O JDK que roda o Gradle e o `jvmTarget` do código são configurações diferentes.

## Referências

- [Kotlin](https://kotlinlang.org/docs/home.html) · [Corrotinas](https://kotlinlang.org/docs/coroutines-overview.html) · [Java 21 API](https://docs.oracle.com/en/java/javase/21/docs/api/)
- [Kotlin no Android](https://developer.android.com/kotlin) · [R8](https://developer.android.com/build/shrink-code)
