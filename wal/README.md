# PostgreSQL WAL

A commit travels WAL buffer → write → fsync; each stage can bottleneck, plus
the sheer WAL volume:

| Subfolder | Problem | Dashboard |
|---|---|---|
| [write_bottleneck](write_bottleneck/) | tiny `wal_buffers` — backends wait for room in the WAL buffer | http://localhost:3030/d/wal-write-bottleneck |
| [fsync_bottleneck](fsync_bottleneck/) | every commit waits for its own WAL fsync | http://localhost:3031/d/wal-fsync-bottleneck |
| [excessive_generation](excessive_generation/) | bloated WAL volume (FPI without compression) | http://localhost:3032/d/wal-excessive-generation |
| [checkpoint_spike](checkpoint_spike/) | periodic TPS dips — checkpoint write/fsync storm | http://localhost:3000/d/ckpt-spike |
| [sync_commit_off_data_loss](sync_commit_off_data_loss/) | `synchronous_commit=off` + kill -9 — acknowledged commits vanish | http://localhost:3236/d/pg-wal-sync-commit-off-data-loss |

```bash
cd excessive_generation
docker compose up -d
docker compose exec -T postgres.bad  pgbench -U postgres -n -c 8 -j 4 -T 600 postgres &
docker compose exec -T postgres.good pgbench -U postgres -n -c 8 -j 4 -T 600 postgres &
wait
docker compose down -v
```
