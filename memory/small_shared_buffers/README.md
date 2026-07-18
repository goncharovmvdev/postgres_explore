# `shared_buffers` too small

**What:** the same ~300MB random-read pgbench load gives `shared_buffers=8MB`
a ~53% hit ratio and ~1.8M `blks_read` in 20s vs 100% and 2 reads at 512MB.
**Why:** the working set doesn't fit the buffer cache.
**Fix:** size `shared_buffers` to the hot working set — classic start ~25% of
RAM — and watch the hit ratio in `pg_stat_database`.

```bash
docker compose up -d
docker compose exec -T postgres.bad  pgbench -U postgres -i -s 20 -q postgres   # ~30s per server
docker compose exec -T postgres.good pgbench -U postgres -i -s 20 -q postgres
docker compose exec -T postgres.bad  psql -U postgres -qc "SELECT pg_stat_reset();"
docker compose exec -T postgres.good psql -U postgres -qc "SELECT pg_stat_reset();"
docker compose exec -T postgres.bad  pgbench -U postgres -n -S -c 4 -j 4 -T 20 postgres | grep tps
docker compose exec -T postgres.good pgbench -U postgres -n -S -c 4 -j 4 -T 20 postgres | grep tps
docker compose exec -T postgres.bad  psql -U postgres -c "SELECT round(100.0 * blks_hit / nullif(blks_hit + blks_read, 0), 1) AS hit_pct FROM pg_stat_database WHERE datname = 'postgres';"
docker compose exec -T postgres.good psql -U postgres -c "SELECT round(100.0 * blks_hit / nullif(blks_hit + blks_read, 0), 1) AS hit_pct FROM pg_stat_database WHERE datname = 'postgres';"
docker compose down -v
```

Dashboard: **http://localhost:3205/d/pg-memory**
