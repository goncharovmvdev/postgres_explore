# Checkpoint spike

**What:** identical pgbench load on two servers, but `spike` dips in TPS
every 30 seconds while `smooth` stays flat.
**Why:** `checkpoint_completion_target=0.05` + `checkpoint_flush_after=0`
dump all dirty pages at once as an fsync storm; spread over ~27s it is
invisible.
**Fix:** `checkpoint_completion_target=0.9`, `checkpoint_timeout` 15min+
with generous `max_wal_size`, `checkpoint_flush_after`, `wal_compression`.

| Parameter | spike | smooth |
|---|---|---|
| `checkpoint_completion_target` | `0.05` | `0.9` |
| `checkpoint_flush_after` | `0` | `256kB` |

```bash
docker compose up -d        # schema created on first start
docker compose exec -T postgres.spike  psql -U postgres -qc 'CHECKPOINT'  # desync the two
sleep 15                                                                 # checkpoint phases
docker compose exec -T postgres.smooth psql -U postgres -qc 'CHECKPOINT'
docker compose exec -T postgres.spike  pgbench -U postgres -c 8 -j 4 -T 600 postgres &
docker compose exec -T postgres.smooth pgbench -U postgres -c 8 -j 4 -T 600 postgres &
wait                        # 10 min of load; Ctrl-C to stop earlier
docker compose down -v
```

Dashboard: **http://localhost:3000/d/ckpt-spike**
