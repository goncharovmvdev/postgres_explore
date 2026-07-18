# Table-level lock contention

**What:** a migration holds `LOCK TABLE … ACCESS EXCLUSIVE` and even plain
SELECTs queue behind it on `relation` waits.
**Why:** AccessExclusiveLock conflicts with every mode, even a SELECT's
AccessShareLock.
**Fix:** run migrations in a low-load window with `SET lock_timeout = '2s'` +
retries; prefer `CREATE INDEX CONCURRENTLY` and `pg_repack` over `VACUUM FULL`.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 7 -j 4 -T 30 -f /stand/holder.pgbench@1 -f /stand/waiter.pgbench@20 postgres
docker compose down -v
```

Dashboard: **http://localhost:3021/d/locks-table-level**
