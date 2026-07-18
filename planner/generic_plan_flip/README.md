# Generic plan flip on skewed data

**What:** after 5 runs for the 99%-of-rows tenant a prepared statement locks
in a generic Seq Scan over 1M rows, ~5x slower for the tiny tenant.
**Why:** after 5 custom plans the planner switches to a generic plan costed
for an average tenant at 50% of the table.
**Fix:** `SET plan_cache_mode = force_custom_plan` for skewed workloads.

```bash
docker compose up -d       # initdb loads 1M rows (~15s)
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT sum(length(pad)) FROM tickets;   -- warm the cache
PREPARE q(int) AS SELECT sum(length(pad)) FROM tickets WHERE tenant = $1;
EXECUTE q(1); EXECUTE q(1); EXECUTE q(1); EXECUTE q(1); EXECUTE q(1);
EXPLAIN (ANALYZE, COSTS OFF) EXECUTE q(2);   -- generic: Seq Scan, tenant = $1
SET plan_cache_mode = force_custom_plan;
EXPLAIN (ANALYZE, COSTS OFF) EXECUTE q(2);   -- fresh plan: Index Scan
SQL
docker compose down -v
```

Dashboard: **http://localhost:3209/d/pg-planner**
