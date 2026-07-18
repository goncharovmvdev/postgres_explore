# Table (heap) bloat

**What:** under the same UPDATE load, autovacuum `off` vs aggressive: `bloat`'s
heap grows without bound while `healthy` plateaus, diverging in 2-3 minutes.
**Why:** every UPDATE leaves a dead row version, and the index on `val`
disables HOT, so only vacuum reclaims space; the index side is
[index_bloat](../index_bloat/).
**Fix:** tune autovacuum (`scale_factor`/`naptime` down), shrink with
`VACUUM FULL`/`pg_repack`, and watch `pgstattuple` `table_len/tuple_len`, not
`dead_tuple_percent`, which reads ~0% at 27x bloat.

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bloat   pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
docker compose exec -T postgres.healthy pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3002/d/table-bloat**
