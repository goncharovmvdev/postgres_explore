# `autovacuum=off`

**What:** with autovacuum off, `n_dead_tup`, heap and index grow unbounded
while the autovacuum-runs counter sits at 0.
**Why:** every UPDATE of an indexed column leaves a dead row version, and only
(auto)vacuum reclaims them.
**Fix:** never leave it off — per-table `autovacuum_enabled=false` included —
run `VACUUM ANALYZE` after bulk loads, and monitor `n_dead_tup` /
`last_autovacuum`.

| Parameter | bad | good |
|---|---|---|
| `autovacuum` | `off` | `on` (aggressive: `scale_factor=0.02`, `naptime=5s`, `cost_delay=0`) |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 8 -j 4 -T 600 -f /stand/workload.pgbench postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3012/d/av-autovacuum-off**
