# Too many partitions

**What:** splitting 1M rows into 1000 partitions makes first planning ~30x
slower, and a generic plan Appends all 1000: ~60ms vs ~0.05ms of planning.
**Why:** planning cost is proportional to partition count, and a generic plan
cannot prune at plan time.
**Fix:** partition by what you prune/detach by; keep counts in the
tens-to-hundreds.

```bash
docker compose up -d       # initdb builds 1000 partitions + 2x1M rows (~1-2 min)
docker compose exec -T postgres psql -U postgres <<'SQL'
EXPLAIN (SUMMARY) SELECT * FROM events_plain WHERE id = 500500;
EXPLAIN (SUMMARY) SELECT * FROM events WHERE id = 500500;
SET plan_cache_mode = force_generic_plan;
PREPARE p(int) AS SELECT * FROM events WHERE id = $1;
EXPLAIN (SUMMARY) EXECUTE p(500500);
SQL
docker compose down -v
```

Dashboard: **http://localhost:3227/d/pg-schema**
