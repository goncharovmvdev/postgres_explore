# Function / implicit cast on an indexed column

**What:** `WHERE lower(email) = …` and `WHERE id = 42::numeric` Seq Scan 2M
rows despite indexes; the same lookups without function/cast are sub-ms.
**Why:** an index only serves predicates matching its expression, and
`lower(col)` or a cast on the column is a different expression.
**Fix:** `CREATE INDEX ON users (lower(email))`; match parameter types to
column types.

```bash
docker compose up -d       # initdb loads 2M rows (~20s)
docker compose exec -T postgres psql -U postgres <<'SQL'
EXPLAIN ANALYZE SELECT * FROM users WHERE lower(email) = 'user42@example.com';  -- Seq Scan
EXPLAIN ANALYZE SELECT * FROM users WHERE id = 42::numeric;                     -- Seq Scan
CREATE INDEX ON users (lower(email));
EXPLAIN ANALYZE SELECT * FROM users WHERE lower(email) = 'user42@example.com';  -- Index Scan
EXPLAIN ANALYZE SELECT * FROM users WHERE id = 42;                              -- Index Scan
SQL
docker compose down -v
```

Dashboard: **http://localhost:3208/d/pg-planner**
