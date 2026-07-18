# `CREATE INDEX` without `CONCURRENTLY` on a live table

**What:** under live UPDATE load a plain `CREATE INDEX` drops 17k tps to
**0** for the seconds of the build, while `CONCURRENTLY` never blocks writers.
**Why:** plain `CREATE INDEX` holds a ShareLock for the whole build, so every
write waits.
**Fix:** on live tables always use `CREATE INDEX CONCURRENTLY`.

```bash
docker compose up -d        # initdb loads 4M rows (~40s)
docker compose exec -T postgres pgbench -U postgres -n -P 1 -c 4 -j 4 -T 40 -f /stand/workload.pgbench postgres &
sleep 5
docker compose exec -T postgres psql -U postgres -c "CREATE INDEX accounts_pad_idx ON accounts (pad);"              # tps drops to 0
docker compose exec -T postgres psql -U postgres -qc "DROP INDEX accounts_pad_idx;"
docker compose exec -T postgres psql -U postgres -c "CREATE INDEX CONCURRENTLY accounts_pad_idx ON accounts (pad);" # tps keeps flowing
wait
docker compose down -v
```

Dashboard: **http://localhost:3202/d/pg-locks**
