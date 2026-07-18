# Default `scale_factor=0.2` on a large table

**What:** on `bad` autovacuum runs at full speed but so rarely that bloat
accumulates between passes, while `good` cleans often in small chunks.
**Why:** the trigger is `threshold + scale_factor * reltuples`, so the default
0.2 on a 1M-row table waits for ~200k dead tuples.
**Fix:** lower `autovacuum_vacuum_scale_factor` to 0.01-0.05 per table; PG17+
also caps the threshold with `autovacuum_vacuum_max_threshold`.

| Parameter | bad | good |
|---|---|---|
| `autovacuum_vacuum_scale_factor` | `0.2` (default) | `0.02` |
| threshold on 1M rows | ~200,000 dead | ~20,000 dead |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3011/d/av-default-scale-factor**
