# WAL fsync bottleneck

**What:** `bad` (`synchronous_commit=on`) does ~1 fsync per commit, `good`
(`off`) near 0 — and gets higher TPS.
**Why:** with `synchronous_commit=on` a commit returns only after its WAL is
fsync'ed, so each small commit pays a full disk round trip.
**Fix:** group commit (`commit_delay`/`commit_siblings`) or batched
transactions; `synchronous_commit=off` only for data you can afford to lose.

| Parameter | bad | good |
|---|---|---|
| `synchronous_commit` | `on` | `off` |
| fsync per commit | ~1 | ~0 |
| durability | full | loses last ~200ms on crash |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bad  psql -U postgres -qc 'CHECKPOINT'   # same FPW start
docker compose exec -T postgres.good psql -U postgres -qc 'CHECKPOINT'
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 16 -j 4 -T 600 postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 16 -j 4 -T 600 postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3031/d/wal-fsync-bottleneck**
