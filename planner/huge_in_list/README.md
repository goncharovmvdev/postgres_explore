# Huge `IN (…)` list from an ORM

**What:** a 100k-id lookup as `IN (…)` literals takes ~43ms — ~22ms parsing —
vs ~24ms as an array literal with 12ms planning; execution is ~10ms in both.
**Why:** every literal becomes a token and a parse/plan node, while an array
travels as one value.
**Fix:** `WHERE id = ANY($1)` with an array parameter; for very large sets a
temp table / `JOIN unnest($1)`.

```bash
docker compose up -d       # initdb loads 1M rows (~10s)
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT 'EXPLAIN ANALYZE SELECT count(*) FROM items WHERE id IN ('  || string_agg(g::text, ',') || ');' AS q_in
FROM generate_series(1, 100000) g \gset
SELECT 'EXPLAIN ANALYZE SELECT count(*) FROM items WHERE id = ANY(''{' || string_agg(g::text, ',') || '}''::int[]);' AS q_any
FROM generate_series(1, 100000) g \gset
\timing on
:q_in
:q_any
SQL
docker compose down -v
```

Dashboard: **http://localhost:3210/d/pg-planner**
