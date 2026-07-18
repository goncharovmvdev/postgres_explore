# LWLock contention

**What:** 64 pgbench clients doing tiny UPDATEs spike `WALWrite`, `WALInsert`
and `LockManager` waits in `pg_stat_activity`, invisible in `pg_locks`.
**Why:** thousands of micro-transactions per second serialize on the same
shared-memory structures.
**Fix:** batch writes, run fewer tiny parallel transactions, tune
`wal_buffers`/`synchronous_commit` for the WAL locks.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 64 -j 8 -T 15 -f /stand/workload.pgbench postgres
docker compose down -v
```

Dashboard: **http://localhost:3024/d/locks-lwlock**
