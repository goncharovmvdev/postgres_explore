# `NOT IN (subquery)` over a nullable column

**What:** one NULL in the subquery makes `NOT IN` return 0 rows instead of
900k, and past `work_mem` it degrades to a per-row scan ~1000x slower than
`NOT EXISTS`.
**Why:** `x NOT IN (…)` is three-valued — one NULL makes it never-true and
blocks the Anti Join transform.
**Fix:** write `NOT EXISTS`; reserve `NOT IN` for short literal lists over
NOT NULL columns.

```bash
docker compose up -d       # initdb loads 1M rows (~10s)
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT count(*) FROM customers WHERE id NOT IN (SELECT customer_id FROM blacklist);  -- 0 (!)
SELECT count(*) FROM customers
WHERE NOT EXISTS (SELECT 1 FROM blacklist b WHERE b.customer_id = customers.id);     -- 900000
DELETE FROM blacklist WHERE customer_id IS NULL;    -- now compare performance
SET work_mem = '64kB';
EXPLAIN ANALYZE SELECT count(*) FROM (SELECT id FROM customers LIMIT 2000) c
WHERE c.id NOT IN (SELECT customer_id FROM blacklist);                               -- ~11 s
EXPLAIN ANALYZE SELECT count(*) FROM (SELECT id FROM customers LIMIT 2000) c
WHERE NOT EXISTS (SELECT 1 FROM blacklist b WHERE b.customer_id = c.id);             -- ~10 ms
SQL
docker compose down -v
```

Dashboard: **http://localhost:3213/d/pg-planner**
