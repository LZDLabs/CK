# Concorrência e paralelismo

## Conceitos

- **Concorrência** é lidar com várias coisas em andamento; **paralelismo** é executá-las ao mesmo tempo.
- **Corrida de dados**: duas threads acessam a mesma memória, ao menos uma escreve, sem sincronização. Em C e C++ é UB.
- **Condição de corrida** é mais ampla e existe até com uma thread: checar e agir com um `await` no meio, ou duas requisições lendo o mesmo saldo.
- **Deadlock** exige exclusão, posse com espera, sem preempção e ciclo. Quebre o ciclo com uma ordem fixa de travas.
- **Lei de Amdahl**: com 10% serial, o ganho máximo é 10×, com qualquer número de núcleos.
- **I/O → assíncrono; CPU → threads ou processos.**

## Exemplo

Fila limitada em C++, com encerramento limpo. Os testes também a compilam com sanitizers:

```cpp run
#include <cassert>
#include <condition_variable>
#include <mutex>
#include <optional>
#include <queue>
#include <atomic>
#include <thread>
#include <vector>

template <class T>
class BoundedQueue {
public:
    explicit BoundedQueue(std::size_t capacity) : capacity_(capacity) {}

    bool push(T value) { // falso se a fila já fechou
        std::unique_lock lock(mutex_);
        // wait com predicado: acordar não garante que a condição vale (spurious wakeup).
        not_full_.wait(lock, [&] { return closed_ || items_.size() < capacity_; });
        if (closed_) return false;
        items_.push(std::move(value));
        lock.unlock();
        not_empty_.notify_one();
        return true;
    }
    std::optional<T> pop() { // vazio só quando fechou E esvaziou
        std::unique_lock lock(mutex_);
        not_empty_.wait(lock, [&] { return closed_ || !items_.empty(); });
        if (items_.empty()) return std::nullopt;
        T value = std::move(items_.front());
        items_.pop();
        lock.unlock();
        not_full_.notify_one();
        return value;
    }
    void close() {
        { std::scoped_lock lock(mutex_); closed_ = true; }
        not_empty_.notify_all();
        not_full_.notify_all();
    }
private:
    const std::size_t capacity_;
    std::mutex mutex_;
    std::condition_variable not_empty_, not_full_;
    std::queue<T> items_;
    bool closed_ = false;
};

int main() {
    BoundedQueue<int> queue(8);
    std::atomic<long> total{0};
    {
        std::vector<std::jthread> workers; // jthread faz join no destrutor
        for (int i = 0; i < 4; ++i)
            workers.emplace_back([&] { while (auto n = queue.pop()) total += *n; });
        for (int i = 1; i <= 1000; ++i) queue.push(i);
        queue.close();
    }
    assert(total == 500500);
    assert(!queue.push(1));
}
```

Corrida sem threads, em JavaScript, e a correção com fila por chave:

```js run
import assert from 'node:assert/strict';
const pause = () => new Promise((r) => setTimeout(r, 1));

let balance = 100;
const unsafePay = async (n) => { const b = balance; await pause(); if (b >= n) balance = b - n; };
await Promise.all([unsafePay(80), unsafePay(80)]);
assert.equal(balance, 20); // dois itens entregues, um só cobrado

const tails = new Map();
function withLock(key, task) {
  const run = (tails.get(key) ?? Promise.resolve()).then(task, task);
  const tail = run.catch(() => {}).finally(() => { if (tails.get(key) === tail) tails.delete(key); });
  tails.set(key, tail);
  return run;
}
balance = 100;
let paid = 0;
const pay = (n) => withLock('ana', async () => { const b = balance; await pause(); if (b >= n) { balance = b - n; paid++; } });
await Promise.all([pay(80), pay(80)]);
assert.deepEqual([balance, paid], [20, 1]);
await pause();
assert.equal(tails.size, 0); // o mapa não cresce para sempre
```

`withLock` só protege **um processo**. Com vários, a garantia tem de estar no banco (`UPDATE … WHERE balance >= $1`).

## Padrões recomendados

- Não compartilhe: passe mensagens ou cópias. Compartilhou, proteja *todo* acesso.
- Seção crítica curta, sem I/O nem callback dentro.
- Toda fila tem limite, e todo trabalho tem cancelamento e prazo.
- Threads de UI (Android, Cocos2d) só recebem o resultado: no Geode, `queueInMainThread`.
- Rode o ThreadSanitizer (`--sanitize thread`) na CI de código nativo.

## Erros comuns

- `volatile` como sincronização em C ou C++ (em Java ele dá visibilidade, mas não atomicidade composta).
- `sleep` para "resolver" corrida.
- Travar A→B em um lugar e B→A em outro.
- Double-checked locking à mão; use `std::call_once`, `static` local ou `by lazy`.
- Um lock por objeto recriado a cada chamada: não protege nada.

## Limitações

Testes não provam ausência de corrida; o TSan só vê o que executou. `memory_order` relaxado exige prova formal: fique no padrão sequencial até medir necessidade.

## Referências

- [Modelo de memória C++](https://en.cppreference.com/w/cpp/language/memory_model) · [ThreadSanitizer](https://clang.llvm.org/docs/ThreadSanitizer.html)
- [Corrotinas: cancelamento](https://kotlinlang.org/docs/cancellation-and-timeouts.html) · [PostgreSQL: isolamento](https://www.postgresql.org/docs/current/transaction-iso.html)
