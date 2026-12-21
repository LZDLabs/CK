# Debugging

Procedimento passo a passo: [skill debug-sistematico](../../skills/debug-sistematico/SKILL.md).

## Conceitos

- **Bug é uma diferença entre o que você acredita e o que acontece.** O trabalho é achar qual crença está errada.
- **Reproduzir → reduzir → localizar → explicar → corrigir → impedir a volta.** Sem explicação, a correção é sorte.
- **Bissecção** serve para commits, entrada, configuração e código: corte o problema pela metade.
- **O primeiro erro do log** costuma ser a causa; os demais são consequência.
- **Heisenbug** (some quando observado) aponta para corrida, memória não inicializada ou tempo.

## Exemplo

Redução automática da entrada que causa a falha (*delta debugging*): de 200 itens para os 2 que importam.

```python run
from collections.abc import Callable


def minimize(items: list, fails: Callable[[list], bool]) -> list:
    """Menor subconjunto (localmente) que ainda falha."""
    assert fails(items), "a entrada completa precisa falhar"
    chunks = 2
    while len(items) >= 2:
        size = -(-len(items) // chunks)
        for start in range(0, len(items), size):
            rest = items[:start] + items[start + size:]
            if rest and fails(rest):
                items, chunks = rest, max(chunks - 1, 2)
                break
        else:
            if chunks >= len(items):
                break
            chunks = min(len(items), chunks * 2)
    return items


runs = 0
def crashes(mods: list[int]) -> bool:  # simula: o jogo cai só com os mods 37 e 161 juntos
    global runs
    runs += 1
    return 37 in mods and 161 in mods


assert minimize(list(range(200)), crashes) == [37, 161]
assert runs < 120, runs
```

Crash nativo: do endereço à linha do código.

```bash
# Linux: pilha de um processo que morreu
gdb -batch -ex run -ex 'bt full' --args ./programa arg
# Travou? Pilha de todas as threads, sem encerrar o processo
gdb -p PID -batch -ex 'thread apply all bt'
# Android: traduz o tombstone usando a .so COM símbolos (antes do strip), do MESMO build
adb logcat -d | "$ANDROID_NDK_HOME/ndk-stack" -sym build/obj/arm64-v8a
"$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-addr2line -Cfe mod.android64.so 0x1a2b3c
```

## Padrões recomendados

- Escreva a hipótese **e** o que a refutaria antes de mexer.
- Mude uma coisa por vez, e desfaça o que não ajudou.
- Compare com o que funciona: outra versão, aparelho ou usuário. O que mudou?
- Rode sanitizers cedo: ASan aponta a linha de um erro de memória que o `gdb` só mostra muito depois.
- Guarde os símbolos de toda versão publicada; sem eles o crash do usuário é ilegível.

## Erros comuns

- Corrigir onde a exceção aparece, e não onde o valor ruim nasceu.
- `if (x != null)` para calar o crash sem perguntar por que ficou nulo.
- Supor que o binário testado é o código que você está lendo. Confira versão e hash.
- Ler só a última linha do erro.
- Aumentar timeout para esconder deadlock.

## Limitações

Build otimizado reordena e elimina variáveis: use `-O1 -g -fno-omit-frame-pointer` para investigar. Depurar altera o tempo e pode esconder corridas.

## Referências

- [GDB](https://sourceware.org/gdb/current/onlinedocs/gdb.html/) · [LLDB](https://lldb.llvm.org/) · [AddressSanitizer](https://clang.llvm.org/docs/AddressSanitizer.html)
- [Crashes nativos no Android](https://source.android.com/docs/core/tests/debug/native-crash) · [ndk-stack](https://developer.android.com/ndk/guides/ndk-stack) · [Chrome DevTools](https://developer.chrome.com/docs/devtools)
