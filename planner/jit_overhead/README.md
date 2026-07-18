# JIT fires on estimated cost, not on actual runtime

**What:** a point query over a 300-partition table runs ~4ms with `jit=off`
and ~190ms with `jit=on` — LLVM compiles ~1200 functions for 299 pruned
subplans on every execution.
**Why:** JIT triggers on *estimated* cost, and the 300-partition Append's
summed estimate crosses `jit_above_cost` before pruning.
**Fix:** `jit = off` for OLTP, or raise `jit_above_cost`.

```bash
docker compose up -d       # initdb builds 300 partitions + 7.5M rows (~1-2 min)
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT sum(val) FROM events_d250;   -- warm the one real partition
EXPLAIN ANALYZE SELECT sum(val) FROM events WHERE day = (SELECT 250);
SET jit = off;
EXPLAIN ANALYZE SELECT sum(val) FROM events WHERE day = (SELECT 250);
SQL
docker compose down -v
```

Dashboard: **http://localhost:3211/d/pg-planner**
