# Bancos de dados

A linguagem está em [SQL](../linguagens/sql.md); aqui ficam modelagem, transações e operação.

## Conceitos

- **ACID**: atomicidade, consistência, isolamento, durabilidade.
- **Isolamento**: o padrão do PostgreSQL (`READ COMMITTED`) permite que duas transações leiam o mesmo saldo. Resolva com `UPDATE` condicional, `SELECT … FOR UPDATE` ou `SERIALIZABLE` com repetição.
- **MVCC**: leitores não bloqueiam escritores. Transação longa impede a limpeza e incha tabelas.
- **Índice B-tree** serve a prefixos: `(a, b)` ajuda em `a` e `a, b`, não em `b` sozinho. Cada índice encarece a escrita.
- **Normalização** evita contradição; desnormalize com medição e com quem mantenha a cópia.
- **Escolha**: SQLite para uma máquina ou app; PostgreSQL como padrão de servidor; Redis para dado que pode sumir.

## Exemplo

Saldo como razão imutável, e a prova de que o índice é usado:

```python run
import sqlite3

db = sqlite3.connect(":memory:", isolation_level=None)
db.executescript("""
CREATE TABLE wallet (user_id INTEGER PRIMARY KEY, balance INTEGER NOT NULL CHECK (balance >= 0)) STRICT;
CREATE TABLE ledger (
  id INTEGER PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES wallet, amount INTEGER NOT NULL,
  request_id TEXT NOT NULL UNIQUE) STRICT;
CREATE INDEX ledger_user ON ledger (user_id, id DESC);
INSERT INTO wallet VALUES (1, 100), (2, 0);
""")


def transfer(source: int, target: int, amount: int, request: str) -> str:
    assert amount > 0
    db.execute("BEGIN IMMEDIATE")  # pega a trava de escrita já; evita SQLITE_BUSY no meio
    try:
        # A condição vai no UPDATE: não existe intervalo entre checar e gravar.
        paid = db.execute("UPDATE wallet SET balance = balance - ? WHERE user_id = ? AND balance >= ?",
                          (amount, source, amount)).rowcount
        if not paid:
            db.execute("ROLLBACK")
            return "saldo insuficiente"
        db.execute("INSERT INTO ledger (user_id, amount, request_id) VALUES (?, ?, ?)", (source, -amount, f"{request}:out"))
        db.execute("INSERT INTO ledger (user_id, amount, request_id) VALUES (?, ?, ?)", (target, amount, f"{request}:in"))
        db.execute("UPDATE wallet SET balance = balance + ? WHERE user_id = ?", (amount, target))
        db.execute("COMMIT")
        return "ok"
    except sqlite3.IntegrityError:
        db.execute("ROLLBACK")
        return "repetida"


def balances() -> list[int]:
    return [b for (b,) in db.execute("SELECT balance FROM wallet ORDER BY user_id")]


assert transfer(1, 2, 70, "r1") == "ok"
assert transfer(1, 2, 20, "r1") == "repetida"      # a transação inteira volta atrás
assert transfer(1, 2, 70, "r2") == "saldo insuficiente"
assert balances() == [30, 70]
assert db.execute("SELECT SUM(amount) FROM ledger").fetchone() == (0,)  # nada criado do nada

plan = " ".join(r[3] for r in db.execute("EXPLAIN QUERY PLAN SELECT * FROM ledger WHERE user_id = 1 ORDER BY id DESC LIMIT 20"))
assert "ledger_user" in plan and "TEMP B-TREE" not in plan, plan
```

## Padrões recomendados

- Migrações versionadas, só para a frente, testadas em cópia. No PostgreSQL: `CREATE INDEX CONCURRENTLY`, `ADD CONSTRAINT … NOT VALID` + `VALIDATE`, e `SET lock_timeout = '5s'`.
- `EXPLAIN (ANALYZE, BUFFERS)` com volume parecido com o real antes de criar índice.
- Índice em toda chave estrangeira usada em `JOIN` ou `DELETE` em cascata: o PostgreSQL não cria sozinho.
- **Backup só existe depois de restaurado.** Teste a restauração e anote o tempo.
- SQLite em servidor: `journal_mode=WAL`, `busy_timeout`, `foreign_keys=ON` (desligado por padrão) e cópia com `VACUUM INTO`, não com `cp`.

## Erros comuns

- Dinheiro em ponto flutuante.
- Tabela chave-valor genérica para tudo: perde tipos, restrições e desempenho.
- Exclusão lógica (`deleted_at`) esquecida em metade das consultas; crie uma *view* ou índice parcial.
- UUID v4 como chave em tabela enorme fragmenta o índice; UUID v7 é ordenado no tempo.
- Editar uma migração já aplicada: os ambientes divergem em silêncio.

## Limitações

SQLite aceita um escritor por vez e não funciona bem em disco de rede. Réplicas de leitura têm atraso: quem acabou de gravar pode não ver o próprio dado.

## Referências

- [PostgreSQL: isolamento](https://www.postgresql.org/docs/current/transaction-iso.html) · [Índices](https://www.postgresql.org/docs/current/indexes.html) · [EXPLAIN](https://www.postgresql.org/docs/current/using-explain.html)
- [SQLite: quando usar](https://www.sqlite.org/whentouse.html) · [WAL](https://www.sqlite.org/wal.html)
