# DDL in the lock queue (no `lock_timeout`)

**What:** an `ALTER TABLE` queued behind one long reader makes 1ms SELECTs
wait ~10s, while `SET lock_timeout='200ms'` makes the ALTER give up fast.
**Why:** lock queues are fair — everyone arriving after the waiting ALTER
waits behind it.
**Fix:** run DDL with a short `lock_timeout` + retries; keep transactions
short.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 6 -j 2 -T 20 -f /stand/reader.pgbench@1 -f /stand/select.pgbench@30 postgres &
sleep 3
docker compose exec -T postgres psql -U postgres -c "ALTER TABLE items ADD COLUMN extra int;"   # queues behind a reader; SELECTs queue behind it
wait
docker compose exec -T postgres psql -U postgres -qc "ALTER TABLE items DROP COLUMN extra;"
docker compose exec -T postgres pgbench -U postgres -n -c 6 -j 2 -T 20 -f /stand/reader.pgbench@1 -f /stand/select.pgbench@30 postgres &
sleep 3
docker compose exec -T postgres psql -U postgres -c "SET lock_timeout = '200ms'; ALTER TABLE items ADD COLUMN extra int;"   # gives up; SELECTs never notice
wait
docker compose down -v
```

Dashboard: **http://localhost:3204/d/pg-locks**
