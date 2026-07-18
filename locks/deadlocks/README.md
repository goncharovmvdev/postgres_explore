# Deadlock

**What:** T1 and T2 update rows 1 and 2 in opposite order, and after the
200ms `deadlock_timeout` postgres rolls back a victim with SQLSTATE 40P01.
**Why:** locks taken in opposite order form a wait cycle, which postgres
resolves by killing one participant.
**Fix:** take locks in one global order; keep transactions short; retry on
40P01.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n --max-tries=20 -c 4 -j 2 -T 10 -f /stand/t1.pgbench -f /stand/t2.pgbench postgres
docker compose exec -T postgres psql -U postgres -c "SELECT deadlocks FROM pg_stat_database WHERE datname = 'postgres';"
docker compose down -v
```

Dashboard: **http://localhost:3022/d/locks-deadlocks**
