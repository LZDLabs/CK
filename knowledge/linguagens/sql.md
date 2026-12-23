# SQL

PostgreSQL para serviços com vários usuários; SQLite para apps locais e uma única instância. Modelagem e operação estão em [bancos de dados](../web/bancos-de-dados.md).

## Conceitos

- **Declarativo**: você descreve o resultado e o planejador escolhe o caminho. `EXPLAIN` mostra a escolha.
- **Ordem lógica**: `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`. Por isso `WHERE` não enxerga apelidos do `SELECT`.
- **`NULL` é "desconhecido"**: `NULL = NULL` não é verdadeiro. Use `IS NULL` ou `IS DISTINCT FROM`.
- **Sem `ORDER BY` não há ordem garantida**, mesmo que pareça.
- **Funções de janela** calculam sobre linhas vizinhas sem agrupá-las: ranking, acumulado, diferença para a anterior.

## Exemplo

Ranking com empate, última partida por jogador e *upsert*. O próprio script confere o resultado:

```sql run
CREATE TABLE matches (
  id INTEGER PRIMARY KEY, player TEXT NOT NULL, points INTEGER NOT NULL CHECK (points >= 0), played_at TEXT NOT NULL
);
INSERT INTO matches (player, points, played_at) VALUES
  ('ana', 10, '2026-01-01'), ('bia', 25, '2026-01-01'), ('ana', 15, '2026-01-03'), ('caio', 5, '2026-01-02');

CREATE TABLE result AS
WITH totals AS (
  SELECT player, SUM(points) AS total FROM matches GROUP BY player
), latest AS (
  SELECT player, points AS last_points,
         ROW_NUMBER() OVER (PARTITION BY player ORDER BY played_at DESC, id DESC) AS n
  FROM matches
)
SELECT RANK() OVER (ORDER BY t.total DESC) AS position, t.player, t.total, l.last_points
FROM totals t JOIN latest l ON l.player = t.player AND l.n = 1;

-- Uma CHECK que falha aborta o script: é o "assert" do SQL.
CREATE TABLE expect (ok INTEGER CHECK (ok = 1));
INSERT INTO expect SELECT COUNT(*) = 2 FROM result WHERE position = 1; -- ana e bia empatam com 25
INSERT INTO expect SELECT position = 3 FROM result WHERE player = 'caio'; -- RANK pula o 2
INSERT INTO expect SELECT last_points = 15 FROM result WHERE player = 'ana';

CREATE TABLE wallet (player TEXT PRIMARY KEY, points INTEGER NOT NULL);
INSERT INTO wallet VALUES ('ana', 5) ON CONFLICT (player) DO UPDATE SET points = points + excluded.points;
INSERT INTO wallet VALUES ('ana', 7) ON CONFLICT (player) DO UPDATE SET points = points + excluded.points;
INSERT INTO expect SELECT points = 12 FROM wallet;

-- NOT IN com NULL nunca é verdadeiro; NOT EXISTS faz o esperado.
CREATE TABLE banned (player TEXT);
INSERT INTO banned VALUES ('caio'), (NULL);
INSERT INTO expect SELECT COUNT(*) = 0 FROM wallet WHERE player NOT IN (SELECT player FROM banned);
INSERT INTO expect SELECT COUNT(*) = 1 FROM wallet w WHERE NOT EXISTS (SELECT 1 FROM banned b WHERE b.player = w.player);
```

## Padrões recomendados

- Parâmetros sempre (`$1`, `?`). Nome de coluna dinâmico sai de uma lista fixa no código.
- Paginação por chave (`WHERE (points, id) < ($1, $2) ORDER BY points DESC, id DESC LIMIT 20`). `OFFSET` grande lê e descarta tudo antes.
- Restrições no banco (`NOT NULL`, `CHECK`, `UNIQUE`, `REFERENCES`): valem para qualquer cliente.
- `UPDATE … SET n = n + 1` em vez de ler, somar e gravar.
- PostgreSQL: `timestamptz`, `text`, `bigint generated always as identity`.

## Erros comuns

- Condição da tabela direita no `WHERE` de um `LEFT JOIN`: vira `INNER JOIN`. Ponha no `ON`.
- Somar depois de dois `JOIN` um-para-muitos: as linhas se multiplicam. Agregue antes, em subconsultas.
- Função sobre a coluna (`WHERE lower(name) = …`) sem índice de expressão: varredura completa.
- `SELECT *` em código: quebra quando a tabela muda e trafega o que não usa.
- `UPDATE` ou `DELETE` sem `WHERE`: rode antes um `SELECT` com a mesma condição, dentro de transação.

## Limitações

Dialetos diferem em tipos, `UPSERT`, JSON e data. SQLite aceita qualquer tipo em qualquer coluna, exceto em tabelas `STRICT`, e permite um escritor por vez.

## Referências

- [PostgreSQL](https://www.postgresql.org/docs/current/sql.html) · [Funções de janela](https://www.postgresql.org/docs/current/tutorial-window.html)
- [SQLite](https://www.sqlite.org/lang.html) · [Use The Index, Luke](https://use-the-index-luke.com/)
