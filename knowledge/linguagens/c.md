# C

Linguagem de sistemas: kernels, drivers, bibliotecas com ABI estável, embarcados. É também a interface comum entre linguagens (FFI).

## Conceitos

- **Memória é manual.** Todo `malloc` tem um dono, e o dono chama `free` uma vez. Documente a posse no nome ou no comentário da função.
- **Comportamento indefinido (UB)** não é "resultado aleatório": o compilador supõe que nunca ocorre e remove código com base nisso. Exemplos: overflow de inteiro com sinal, acesso fora do array, uso após `free`, leitura de variável não inicializada, violação de aliasing.
- **Arrays decaem para ponteiros** ao virar argumento. `sizeof(param)` dá o tamanho do ponteiro, então passe o tamanho junto.
- **Strings** são bytes até o `\0`. Tamanho em bytes não é número de caracteres em UTF-8.
- **Promoção de inteiros**: tipos menores que `int` viram `int` nas contas; misturar com e sem sinal converte para sem sinal (`-1 < 1u` é falso).

## Exemplo

Vetor dinâmico com checagem de overflow e saída única de limpeza:

```c run
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>

typedef struct { int *data; size_t len, cap; } IntVec;

/* Falso se faltar memória; nesse caso o vetor continua válido. */
static bool vec_push(IntVec *v, int value) {
    if (v->len == v->cap) {
        size_t cap = v->cap ? v->cap * 2 : 8;
        if (cap < v->cap || cap > SIZE_MAX / sizeof *v->data) return false;
        int *grown = realloc(v->data, cap * sizeof *grown); /* não sobrescreva v->data antes de conferir */
        if (!grown) return false;
        v->data = grown;
        v->cap = cap;
    }
    v->data[v->len++] = value;
    return true;
}

static void vec_free(IntVec *v) {
    free(v->data);
    *v = (IntVec){0}; /* um segundo free vira free(NULL), que é seguro */
}

int main(void) {
    IntVec v = {0};
    int rc = 1;
    for (int i = 0; i < 1000; i++)
        if (!vec_push(&v, i * i)) goto done;
    assert(v.len == 1000 && v.data[999] == 998001);
    rc = 0;
done:
    vec_free(&v);
    vec_free(&v);
    return rc;
}
```

## Padrões recomendados

- Compile com `-std=c17 -Wall -Wextra -Wconversion -Werror` e teste com `-fsanitize=address,undefined`.
- `sizeof *ptr` em vez de `sizeof(Tipo)`: continua certo se o tipo mudar.
- `goto done` para limpeza com vários recursos; evita `free` duplicado em cada saída.
- Tipos opacos (`typedef struct Foo Foo;` no header) para esconder campos e preservar a ABI.
- `snprintf` com checagem de retorno (`n < 0 || (size_t)n >= size` significa truncado).
- Use `const` em parâmetros que não mudam e `static` em tudo o que não sai do arquivo.

## Erros comuns

| Erro | Correção |
|---|---|
| `p = realloc(p, n)` | Se falhar, vaza o bloco antigo; use um temporário |
| `strncpy` como "strcpy seguro" | Não garante o `\0`; use `snprintf` |
| `for (size_t i = n - 1; i >= 0; i--)` | Laço infinito: sem sinal nunca é negativo. Use `for (size_t i = n; i-- > 0;)` |
| `if (a + b < a)` com `int` | UB; compare antes: `a > INT_MAX - b` |
| Macro com argumento avaliado duas vezes | Função `static inline` |
| `assert` para validar entrada | Some com `-DNDEBUG`; valide com `if` |

## Limitações

Sem generics de verdade, RAII, namespaces ou contêineres padrão. Sanitizers só acham erros nos caminhos executados. `_Atomic` e threads (`<threads.h>`) são opcionais e faltam em algumas libc.

## Referências

- [Padrão C (rascunhos do WG14)](https://www.open-std.org/jtc1/sc22/wg14/) · [cppreference: C](https://en.cppreference.com/w/c)
- [SEI CERT C](https://wiki.sei.cmu.edu/confluence/display/c) · [Opções de aviso do GCC](https://gcc.gnu.org/onlinedocs/gcc/Warning-Options.html)
