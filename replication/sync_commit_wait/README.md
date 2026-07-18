# Synchronous commit vs a lagging replica

**What:** `synchronous_commit=remote_apply` drops pgbench from ~8000 tps /
0.5ms to ~19 tps / 210ms — commit latency equals the 200ms `replay_lag`.
**Why:** `remote_apply` makes every COMMIT wait for the replica to apply it.
**Fix:** pick the weakest `synchronous_commit` level the data tolerates, keep
sync replicas close and fast, monitor `pg_stat_replication` lags.

```bash
docker compose up -d       # first start: replica runs pg_basebackup, wait ~30s
docker compose exec -T postgres.primary pgbench -U postgres -i -q postgres
docker compose exec -T postgres.primary psql -U postgres -c "SELECT count(*) FROM pg_stat_replication;"   # wait until 1
docker compose exec -T postgres.primary psql -U postgres -qc "ALTER SYSTEM SET synchronous_standby_names = '*';" -qc "SELECT pg_reload_conf();"
docker compose exec -T -e PGOPTIONS="-c synchronous_commit=local" postgres.primary pgbench -U postgres -n -N -c 4 -j 4 -T 10 postgres | grep -E "tps|latency average"
docker compose exec -T -e PGOPTIONS="-c synchronous_commit=remote_apply" postgres.primary pgbench -U postgres -n -N -c 4 -j 4 -T 10 postgres | grep -E "tps|latency average"
docker compose down -v
```

Dashboard: **http://localhost:3220/d/pg-replication**
