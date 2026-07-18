# Retention: mass DELETE vs DROP PARTITION

**What:** deleting 1M of 3M rows takes ~0.5s, hundreds of MB of WAL, and no
freed disk; dropping the same 1M-row partition takes ~10ms and ~kB of WAL.
**Why:** DELETE marks each row dead one by one; DROP just unlinks files.
**Fix:** partition by the retention key and `DROP`/`DETACH` old partitions.

```bash
docker compose up -d       # initdb loads 2x3M rows (~40s)
docker compose exec -T postgres psql -U postgres <<'SQL'
\timing on
DELETE FROM logs_plain WHERE day = 1;
SELECT n_dead_tup, pg_size_pretty(pg_total_relation_size('logs_plain')) AS size
FROM pg_stat_user_tables WHERE relname = 'logs_plain';
DROP TABLE logs_part_d1;                 -- the partition with the same 1M rows
SQL
docker compose down -v
```

Dashboard: **http://localhost:3221/d/pg-schema**
