# Subtransaction overflow (>64 savepoints)

**What:** one open transaction with 100 savepoints drops reader tps ~2x and
causes tens of millions of pg_subtrans SLRU lookups.
**Why:** past 64 subxids the `PGPROC_MAX_CACHED_SUBXIDS` cache overflows, and
every concurrent snapshot resolves tuple xids through the pg_subtrans SLRU.
**Fix:** keep savepoint nesting under 64 per transaction; watch
`pg_stat_slru`.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 16 -j 8 -T 10 -f /stand/read.pgbench postgres | grep tps   # baseline
docker compose exec -T postgres pgbench -U postgres -n -c 1 -t 1 -f /stand/overflow.pgbench postgres &   # 100 savepoints, held open
sleep 2
docker compose exec -T postgres pgbench -U postgres -n -c 16 -j 8 -T 10 -f /stand/read.pgbench postgres | grep tps   # readers hit SubtransSLRU
wait
docker compose down -v
```

Dashboard: **http://localhost:3232/d/pg-vacuum**
