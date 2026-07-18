# Recovery conflict: the primary's vacuum kills replica queries

**What:** the primary's VACUUM replay kills the replica's report with `ERROR:
canceling statement due to conflict with recovery`.
**Why:** after `max_standby_streaming_delay` (2s here, 30s default) the
replica kills conflicting queries rather than fall further behind.
**Fix:** choose feedback on, a longer `max_standby_streaming_delay`, or a
dedicated reporting replica.

```bash
docker compose up -d       # first start: replica runs pg_basebackup, wait ~30s
docker compose exec -T postgres.primary psql -U postgres -c "SELECT count(*) FROM pg_stat_replication;"   # wait until 1
docker compose exec -T postgres.replica pgbench -U postgres -n -c 1 -t 1 -f /stand/report.pgbench postgres &   # 30s report on the replica
sleep 2
docker compose exec -T postgres.primary psql -U postgres -qc "DELETE FROM report_data WHERE id % 2 = 0;" -qc "VACUUM report_data;"
wait                        # the report dies: conflict with recovery
docker compose exec -T postgres.replica psql -U postgres -c "SELECT confl_snapshot FROM pg_stat_database_conflicts WHERE datname = 'postgres';"
docker compose exec -T postgres.primary psql -U postgres -qc "INSERT INTO report_data SELECT g, g FROM generate_series(1, 1000000) g ON CONFLICT DO NOTHING;"   # restore for re-runs
docker compose down -v
```

Dashboard: **http://localhost:3218/d/pg-replication**
