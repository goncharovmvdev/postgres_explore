# Row-level lock contention

**What:** an open transaction updates row id=1 and 8 more sessions queue on
the same row with `tuple` / `transactionid` waits.
**Why:** a row lock is held until commit, so updates of the same row serialize.
**Fix:** avoid hot rows via sharded counters or journal + rollups; keep
transactions short; `FOR UPDATE SKIP LOCKED` for queues.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 9 -j 4 -T 30 -f /stand/holder.pgbench@1 -f /stand/waiter.pgbench@20 postgres
docker compose down -v
```

Dashboard: **http://localhost:3020/d/locks-row-level**
