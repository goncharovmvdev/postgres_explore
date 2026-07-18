# Idle in transaction holds back vacuum

**What:** one idle-in-transaction session makes `VACUUM VERBOSE` report "N
dead but not yet removable" in every table until it is terminated.
**Why:** the open snapshot pins xmin, and vacuum may not remove any tuple
deleted after that point.
**Fix:** `idle_in_transaction_session_timeout` + short transactions in the app.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -i -q postgres
docker compose exec -T postgres psql -U postgres -qc "VACUUM ANALYZE pgbench_accounts;"
docker compose exec -T postgres pgbench -U postgres -n -c 1 -t 1 -f /stand/idler.pgbench postgres &   # holds xmin for 25s
docker compose exec -T postgres pgbench -U postgres -n -N -c 4 -j 4 -T 15 postgres | grep tps
docker compose exec -T postgres psql -U postgres -c "VACUUM (VERBOSE) pgbench_accounts;" 2>&1 | grep removable   # dead rows NOT removable
wait
docker compose exec -T postgres psql -U postgres -c "VACUUM (VERBOSE) pgbench_accounts;" 2>&1 | grep removable   # now they are
docker compose down -v
```

Dashboard: **http://localhost:3229/d/pg-vacuum**
