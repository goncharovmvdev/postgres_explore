# `work_mem` too small: sorts spill to disk

**What:** sorting ~130MB under the default `work_mem=4MB` becomes an external
merge sort writing ~115MB of temp files, ~1.5x slower than in-memory
quicksort.
**Why:** any sort/hash bigger than `work_mem` must go through temp files.
**Fix:** size `work_mem` for the workload — it is per sort node per backend —
and watch `pg_stat_database.temp_files/temp_bytes`.

```bash
docker compose up -d       # initdb loads 1M rows (~15s)
docker compose exec -T postgres psql -U postgres <<'SQL'
EXPLAIN (ANALYZE, COSTS OFF) SELECT * FROM big ORDER BY k OFFSET 1000000;  -- external merge
SELECT temp_files, pg_size_pretty(temp_bytes) FROM pg_stat_database WHERE datname = 'postgres';
SET work_mem = '512MB';
EXPLAIN (ANALYZE, COSTS OFF) SELECT * FROM big ORDER BY k OFFSET 1000000;  -- quicksort
SQL
docker compose down -v
```

Dashboard: **http://localhost:3206/d/pg-memory**
