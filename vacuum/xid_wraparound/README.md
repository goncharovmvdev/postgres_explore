# XID wraparound pressure: `autovacuum=off` does not mean "no vacuum"

**What:** with autovacuum off, burning XIDs past `autovacuum_freeze_max_age` —
100k here, default 200M — still triggers a forced anti-wraparound autovacuum
that freezes the 1M rows.
**Why:** XIDs are a 32-bit counter, and every table's `relfrozenxid` must
advance before ~2.1B or the cluster stops accepting writes.
**Fix:** never leave autovacuum off; monitor `age(datfrozenxid)` /
`age(relfrozenxid)` and keep vacuum unblocked.

```bash
docker compose up -d        # initdb loads 1M rows (~15s)
docker compose exec -T postgres psql -U postgres -c "SELECT age(datfrozenxid) FROM pg_database WHERE datname = 'postgres';"
docker compose exec -T postgres pgbench -U postgres -n -c 8 -j 8 -t 15000 -f /stand/burn.pgbench postgres | grep tps   # burns 120k xids > the 100k limit
docker compose exec -T postgres psql -U postgres -c "SELECT age(datfrozenxid) FROM pg_database WHERE datname = 'postgres';"
# autovacuum=off, yet the anti-wraparound vacuum arrives — watch the wraparound-distance panel
docker compose down -v
```

Dashboard: **http://localhost:3235/d/pg-vacuum**
