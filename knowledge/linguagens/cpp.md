# C++

Projetos base: templates [cpp-cmake](../../templates/cpp-cmake/CMakeLists.txt) (C++20) e [cpp-geode-mod](../../templates/cpp-geode-mod/CMakeLists.txt) (C++23).

## Conceitos

- **RAII**: o recurso é adquirido no construtor e liberado no destrutor. Vale para memória, arquivo, mutex e transação. É a ideia central da linguagem.
- **Posse no tipo**: valor > `unique_ptr` (um dono) > `shared_ptr` (vários donos, custo atômico). `T*` e `T&` apenas observam.
- **Regra do zero**: se os membros já cuidam de si, não escreva destrutor, cópia nem move. Se precisar de um, pense nos cinco.
- **Move** transfere recursos. O objeto movido fica válido, mas com valor não especificado: só destrua ou reatribua.
- **`string_view` e `span` não possuem nada**: não os guarde além da vida do original.
- **Garantias de exceção**: básica (sem vazamento), forte (tudo ou nada), `noexcept`. `vector` só move ao crescer se o move for `noexcept`.

## Exemplo

Recurso externo com posse exclusiva e erro como valor:

```cpp run
#include <cassert>
#include <charconv>
#include <memory>
#include <optional>
#include <string_view>
#include <utility>
#include <vector>

// API em C simulada: handle inteiro, precisa de close.
static int open_handles = 0;
static int c_open() { ++open_handles; return 7; }
static void c_close(int) { --open_handles; }

class Handle {
public:
    Handle() : fd_(c_open()) {}
    ~Handle() { if (fd_ >= 0) c_close(fd_); }
    Handle(Handle&& o) noexcept : fd_(std::exchange(o.fd_, -1)) {}
    Handle& operator=(Handle&& o) noexcept { std::swap(fd_, o.fd_); return *this; }
    Handle(const Handle&) = delete;
    Handle& operator=(const Handle&) = delete;
private:
    int fd_;
};

// from_chars: sem locale, sem exceção, sem alocação; confere se consumiu tudo.
static std::optional<int> parse_int(std::string_view s) {
    int value = 0;
    const char* end = s.data() + s.size();
    const auto [ptr, ec] = std::from_chars(s.data(), end, value);
    if (ec != std::errc{} || ptr != end) return std::nullopt;
    return value;
}

int main() {
    {
        std::vector<Handle> handles;
        for (int i = 0; i < 10; ++i) handles.emplace_back();
        assert(open_handles == 10);
        handles.pop_back();
        assert(open_handles == 9);
    }
    assert(open_handles == 0);

    assert(parse_int("42") == 42);
    assert(!parse_int("42x") && !parse_int("") && !parse_int("99999999999"));

    std::vector<int> v{1, 2, 3, 4, 5, 6};
    std::erase_if(v, [](int x) { return x % 2 == 0; }); // apagar durante o laço invalida iteradores
    assert((v == std::vector{1, 3, 5}));
}
```

## Padrões recomendados

- CMake por alvo: `target_link_libraries(app PRIVATE lib)`; nunca `include_directories` global.
- `std::optional` ou `std::expected` (C++23) para falha esperada; exceção para o que quem chamou não consegue tratar ali.
- `enum class`, `override`, `[[nodiscard]]`, construtor de um argumento `explicit`.
- `std::scoped_lock` para travar vários mutexes sem deadlock.
- Lambda que sobrevive à função captura por valor. Em mods Geode, capture `Ref<T>`/`WeakRef<T>`, não `this` cru: a tela pode fechar antes da resposta HTTP.
- Rode os testes com ASan+UBSan e, em separado, com TSan: `build-system/cpp.sh PROJETO --sanitize address`.

## Erros comuns

| Erro | Efeito |
|---|---|
| Guardar referência a item de `vector` e depois `push_back` | Referência inválida quando realoca |
| `string_view` de um temporário | Lê memória liberada |
| Classe base sem destrutor virtual, apagada pela base | UB |
| `map[key]` só para consultar | Insere um item; use `find` ou `contains` |
| Ordem de inicialização de globais entre arquivos | Indefinida; use `static` dentro de função |
| `std::move` no `return` de variável local | Atrapalha a elisão de cópia |
| Ciclo de `shared_ptr` | Vaza; quebre com `weak_ptr` |

## Limitações

Não há ABI estável entre compiladores nem entre STLs (`libc++` e `libstdc++` não se misturam), então exponha uma fronteira em C. O suporte a recursos novos depende da biblioteca, não só do compilador: o Clang 19 do NDK r28 aceita C++23, mas a libc++ dele não tem `std::atomic_ref` (veja [toolchains](../../toolchains/README.md)).

## Referências

- [cppreference](https://en.cppreference.com/w/cpp) · [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines)
- [Suporte por compilador](https://en.cppreference.com/w/cpp/compiler_support) · [CMake](https://cmake.org/cmake/help/latest/)
