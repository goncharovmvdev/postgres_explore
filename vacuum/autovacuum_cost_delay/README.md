# Autovacuum throttled by `cost_delay`

**What:** autovacuum runs more often on `bad`, yet after ~6 minutes of the
same UPDATE load `bad` is ~10x bloated vs ~1.1x.
**Why:** vacuum sleeps `autovacuum_vacuum_cost_delay` every
`autovacuum_vacuum_cost_limit` cost units, so a throttled pass cleans slower
than dead tuples arrive.
**Fix:** set `autovacuum_vacuum_cost_delay` to 2ms or `0`, `cost_limit`
1000-2000, enough workers; verify with `log_autovacuum_min_duration=0` and
`n_dead_tup`.

| Parameter | bad | good |
|---|---|---|
| `autovacuum_vacuum_cost_delay` | `20ms` | `0` |
| `autovacuum_vacuum_cost_limit` | `50` | `200` |
| `autovacuum_max_workers` | `1` | `3` |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 16 -j 4 -T 600 -f /stand/workload.pgbench postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 16 -j 4 -T 600 -f /stand/workload.pgbench postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3010/d/av-large-cost-delay**
