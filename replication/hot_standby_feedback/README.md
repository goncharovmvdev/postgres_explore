# `hot_standby_feedback`: replica queries bloat the primary

**What:** a long replica query makes VACUUM on the primary keep dead tuples,
visible only in `pg_stat_replication.backend_xmin`.
**Why:** with `hot_standby_feedback=on` the replica exports its oldest xmin
to the primary to shield its queries from cancellation.
**Fix:** cap replica query length, or turn feedback off and accept
cancellations.

```bash
docker compose up -d       # first start: replica runs pg_basebackup, wait ~30s
docker compose exec -T postgres.primary pgbench -U postgres -i -q postgres
docker compose exec -T postgres.primary psql -U postgres -c "SELECT count(*) FROM pg_stat_replication;"   # wait until 1
docker compose exec -T postgres.replica pgbench -U postgres -n -c 1 -t 1 -f /stand/report.pgbench postgres &   # report pins xmin via feedback
docker compose exec -T postgres.primary pgbench -U postgres -n -N -c 4 -j 4 -T 15 postgres | grep tps
docker compose exec -T postgres.primary psql -U postgres -c "VACUUM (VERBOSE) pgbench_accounts;" 2>&1 | grep removable   # vacuum stalls
wait
sleep 10                    # feedback xmin release reaches the primary
docker compose exec -T postgres.primary psql -U postgres -c "VACUUM (VERBOSE) pgbench_accounts;" 2>&1 | grep removable   # now clean
docker compose down -v
```

Dashboard: **http://localhost:3217/d/pg-replication**
