# Rust

Segurança de memória sem coletor de lixo. Boa escolha para CLIs, serviços de rede, WebAssembly e bibliotecas nativas.

## Conceitos

- **Posse**: cada valor tem um dono; atribuir move. Ao sair do escopo, `drop` libera.
- **Empréstimo**: várias `&T` **ou** uma única `&mut T`. Isso elimina corridas de dados em tempo de compilação.
- **Tempo de vida** (`'a`) descreve relações entre referências; não prolonga nada.
- **`Result` e `?`** propagam erros. `panic!` é para bug, não para entrada ruim.
- **`Send` e `Sync`**: o compilador impede mandar para outra thread o que não é seguro.

## Exemplo

```rust run
use std::{collections::HashMap, fmt, num::ParseIntError, sync::{Arc, Mutex}, thread};

#[derive(Debug, PartialEq)]
enum LineError {
    MissingSeparator,
    BadPoints(ParseIntError),
}

impl fmt::Display for LineError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::MissingSeparator => write!(f, "falta ':'"),
            Self::BadPoints(e) => write!(f, "pontos inválidos: {e}"),
        }
    }
}
impl std::error::Error for LineError {}
impl From<ParseIntError> for LineError {
    fn from(e: ParseIntError) -> Self { Self::BadPoints(e) } // permite usar `?`
}

// Devolve fatias da entrada: nenhuma alocação.
fn parse(line: &str) -> Result<(&str, u32), LineError> {
    let (name, points) = line.split_once(':').ok_or(LineError::MissingSeparator)?;
    Ok((name.trim(), points.trim().parse()?))
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    assert_eq!(parse("ana: 10")?, ("ana", 10));
    assert_eq!(parse("ana"), Err(LineError::MissingSeparator));
    assert!(matches!(parse("ana: -1"), Err(LineError::BadPoints(_))));

    let totals = Arc::new(Mutex::new(HashMap::new()));
    let handles: Vec<_> = (0..4).map(|_| {
        let totals = Arc::clone(&totals);
        thread::spawn(move || {
            for _ in 0..1000 {
                // A trava é solta no fim da instrução.
                *totals.lock().unwrap().entry("ana").or_insert(0) += 1;
            }
        })
    }).collect();
    for h in handles { h.join().expect("a thread entrou em pânico"); }
    assert_eq!(totals.lock().unwrap()["ana"], 4000);
    Ok(())
}
```

## Padrões recomendados

- Receba `&str` e `&[T]`; devolva `String` e `Vec<T>` quando houver transferência de posse.
- `thiserror` em bibliotecas e `anyhow` em aplicações.
- `cargo clippy -- -D warnings`, `cargo fmt --check` e `cargo test` na CI; `Cargo.lock` versionado em aplicações.
- *Newtypes* (`struct UserId(u64)`) para não trocar argumentos do mesmo tipo.
- `unsafe` isolado, pequeno, com comentário `// SAFETY:` e testado no Miri.

## Erros comuns

- `clone()` em tudo para calar o compilador: reveja quem deve ser o dono.
- `unwrap()` em entrada externa.
- Segurar `MutexGuard` de `std` através de `.await`: trava a tarefa. Reduza o escopo ou use o mutex do Tokio.
- Overflow de inteiro: pânico em debug, dá a volta em release. Use `checked_add` quando importar.
- Bloquear a thread dentro de `async`; use `spawn_blocking`.

## Limitações

Compilação lenta, curva de aprendizado alta, sem ABI Rust estável (use `extern "C"`). Estruturas com ciclos, como grafos, pedem índices ou arenas.

## Referências

- [The Rust Programming Language](https://doc.rust-lang.org/book/) · [Biblioteca padrão](https://doc.rust-lang.org/std/)
- [Rustonomicon (unsafe)](https://doc.rust-lang.org/nomicon/) · [Cargo](https://doc.rust-lang.org/cargo/)
