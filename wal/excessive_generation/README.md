# Excessive WAL generation

**What:** same TPC-B load, equal TPS — but `bad` generates several times more
WAL per commit than `good`.
**Why:** each post-checkpoint page change writes a full 8KB image to WAL,
multiplied by `wal_compression=off`, frequent checkpoints, `wal_log_hints=on`.
**Fix:** `wal_compression=lz4`, `checkpoint_timeout` 15min+, generous
`max_wal_size`, `wal_log_hints` only for `pg_rewind`, keep `full_page_writes`.

| Parameter | bad | good |
|---|---|---|
| `wal_compression` | `off` | `lz4` |
| `wal_log_hints` | `on` | `off` |
| `checkpoint_timeout` | `30s` | `15min` |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 8 -j 4 -T 600 postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 8 -j 4 -T 600 postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3032/d/wal-excessive-generation**
