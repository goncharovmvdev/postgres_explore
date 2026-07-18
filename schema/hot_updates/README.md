# Index on an updated column kills HOT updates

**What:** indexing the updated column `val` drops HOT updates from ~100% to
0% and bloats the index ~40% in 15s of identical load.
**Why:** a HOT update rewrites the row in the same page and skips indexes,
but only if no indexed column changed.
**Fix:** don't index hot-updated columns unless a query needs it; keep
`fillfactor` headroom.

```bash
docker compose up -d       # initdb loads 2x200k rows (~10s)
for t in counters_hot counters_idx; do
  docker compose exec -T postgres sh -c 'echo "\set id random(1, 200000)
UPDATE '$t' SET val = val + 1 WHERE id = :id;" > /tmp/u.sql &&
    pgbench -U postgres -n -f /tmp/u.sql -c 4 -j 4 -T 15 postgres' | grep tps
done
docker compose exec -T postgres psql -U postgres \
  -c "SELECT relname, n_tup_upd, n_tup_hot_upd,
             pg_size_pretty(pg_indexes_size(relid)) AS indexes
      FROM pg_stat_user_tables WHERE relname LIKE 'counters%' ORDER BY relname;"
docker compose down -v
```

Dashboard: **http://localhost:3223/d/pg-schema**
