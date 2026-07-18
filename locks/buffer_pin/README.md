# Buffer pin waits

**What:** a parked cursor keeps a heap page pinned and `VACUUM FREEZE` hangs
on `wait_event = BufferPin` until the cursor closes.
**Why:** a cleanup lock requires the page unpinned, and a parked cursor pins
it indefinitely.
**Fix:** close cursors and transactions promptly — `BufferPin` in production
means find the long-lived cursor.

```bash
docker compose up -d
docker compose exec -T postgres psql -U postgres -qc "UPDATE accounts SET balance = balance + 1;"
docker compose exec -T postgres pgbench -U postgres -n -c 1 -t 2 -f /stand/pin.pgbench postgres &
sleep 1
docker compose exec -T postgres psql -U postgres -c "VACUUM (FREEZE, VERBOSE) accounts;"   # waits on BufferPin
wait
docker compose down -v
```

Dashboard: **http://localhost:3025/d/locks-buffer-pin**
