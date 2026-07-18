# Stale statistics after a bulk load

**What:** a 300k-row bulk load without ANALYZE leaves the estimate at ~1 row,
picking a Nested Loop several times slower than the post-ANALYZE Hash Join.
**Why:** the planner only knows the distribution as of the last ANALYZE.
**Fix:** run `ANALYZE` right after bulk loads; don't leave autovacuum off.

```bash
docker compose up -d       # initdb loads 3M rows (~30s)
docker compose exec -T postgres psql -U postgres <<'SQL'
INSERT INTO orders SELECT 1000000 + g, 'pending' FROM generate_series(1, 300000) g;
INSERT INTO items  SELECT 1000000 + (random()*299999)::int + 1, random()*100 FROM generate_series(1, 600000);
EXPLAIN ANALYZE SELECT count(*) FROM orders o JOIN items i ON i.order_id = o.id WHERE o.status = 'pending';
ANALYZE orders; ANALYZE items;
EXPLAIN ANALYZE SELECT count(*) FROM orders o JOIN items i ON i.order_id = o.id WHERE o.status = 'pending';
SQL
docker compose down -v     # to re-run, recreate the stand
```

Dashboard: **http://localhost:3215/d/pg-planner**
