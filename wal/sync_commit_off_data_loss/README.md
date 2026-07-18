# The price of `synchronous_commit=off`: losing acknowledged commits

**What:** after `kill -9`, `good` keeps every acknowledged transaction while
`bad` (`synchronous_commit=off`) loses the last ~200ms of acknowledged
commits.
**Why:** with `off` a commit returns once its record is in shared memory, and
the walwriter flushes only every `wal_writer_delay` (200ms).
**Fix:** use `off` only for data you can afford to lose; for durable
throughput use group commit (`commit_delay`/`commit_siblings`) or batching.

```bash
docker compose up -d
docker compose exec -T postgres.bad psql -U postgres -qc "TRUNCATE payments;"
docker compose exec -T -e PGPASSWORD=postgres postgres.good pgbench -h postgres.bad -U postgres -n -c 4 -j 4 -T 15 -f /stand/ins.pgbench postgres | grep processed &
sleep 5
docker compose kill -s SIGKILL postgres.bad
wait                        # pgbench prints how many commits were ACKNOWLEDGED
docker compose start postgres.bad && sleep 8
docker compose exec -T postgres.bad psql -U postgres -c "SELECT count(*) FROM payments;"   # fewer survived
# swap bad <-> good and repeat: with synchronous_commit=on nothing is lost
docker compose down -v
```

Dashboard: **http://localhost:3236/d/pg-wal-sync-commit-off-data-loss**
