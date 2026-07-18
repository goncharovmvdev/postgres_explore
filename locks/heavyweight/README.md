# Heavyweight lock waits

**What:** a holder takes `LOCK TABLE … IN EXCLUSIVE MODE` and 10 writers wait
in `pg_locks` with `granted=false` while bare SELECTs pass.
**Why:** heavyweight locks are held to transaction end and queue behind
conflicting modes, visible in `pg_locks` and via `log_lock_waits=on`.
**Fix:** keep transactions short, take the minimal lock level, and set
`lock_timeout` so waiters fail fast and retry.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 11 -j 4 -T 30 -f /stand/holder.pgbench@1 -f /stand/waiter.pgbench@20 postgres
docker compose down -v
```

Dashboard: **http://localhost:3023/d/locks-heavyweight**
