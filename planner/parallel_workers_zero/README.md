# `max_parallel_workers_per_gather=0`

**What:** a CPU-heavy aggregate over 5M cached rows takes ~435ms on one core
vs ~110ms with default parallelism and 3 workers.
**Why:** old "stability" tuning or a pre-9.6 config silently makes every big
scan run single-core on a 16-core machine.
**Fix:** leave `max_parallel_workers_per_gather` at the default 2 or higher;
size `max_parallel_workers` / `max_worker_processes` to the machine.

```bash
docker compose up -d       # initdb loads 5M rows (~30s)
docker compose exec -T postgres psql -U postgres \
  -c "EXPLAIN (ANALYZE, COSTS OFF) SELECT count(*), avg(sqrt(val)) FROM readings;" \
  -c "SET max_parallel_workers_per_gather = 4;
      EXPLAIN (ANALYZE, COSTS OFF) SELECT count(*), avg(sqrt(val)) FROM readings;"
docker compose down -v
```

Dashboard: **http://localhost:3239/d/pg-planner**
