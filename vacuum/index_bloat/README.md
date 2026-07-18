# Index bloat

**What:** under the same UPDATE load on an indexed column, autovacuum `off` vs
aggressive: `bloat`'s index grows without bound while `healthy` plateaus,
diverging in 2-3 minutes.
**Why:** the index on `val` prevents HOT, so every UPDATE adds a dead index
entry that only vacuum makes reusable.
**Fix:** tune autovacuum, use `REINDEX INDEX CONCURRENTLY` on bloated indexes,
and monitor `pgstatindex` and `n_tup_hot_upd`/`n_tup_upd`.

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bloat   pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
docker compose exec -T postgres.healthy pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3001/d/index-bloat**
