# WAL write bottleneck (`wal_buffers`)

**What:** 64kB `wal_buffers` overflows constantly — `wal_buffers_full` climbs
and backends wait on `WALWrite`/`WALBufferFull` — while 16MB gives ~0 waits.
**Why:** a backend that finds the WAL buffer full must flush it to disk
itself.
**Fix:** `wal_buffers` 16-64MB, small `wal_writer_delay`, larger
`wal_writer_flush_after`.

| Parameter | bad | good |
|---|---|---|
| `wal_buffers` | `64kB` | `16MB` |
| `wal_writer_delay` | `200ms` | `10ms` |
| `wal_writer_flush_after` | `128kB` | `1MB` |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.bad  psql -U postgres -qc 'CHECKPOINT'   # same FPW start
docker compose exec -T postgres.good psql -U postgres -qc 'CHECKPOINT'
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 12 -j 4 -T 600 -f /stand/workload.pgbench postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 12 -j 4 -T 600 -f /stand/workload.pgbench postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3030/d/wal-write-bottleneck**
