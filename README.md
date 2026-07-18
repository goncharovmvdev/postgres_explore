# postgres_explore — hands-on PostgreSQL performance stands

Self-contained stands, each demonstrating **one** PostgreSQL 18 performance
problem live.

```bash
cd schema/missing_index
docker compose up -d       # first start loads the data via initdb/
# run the commands from its README
docker compose down -v
```

PG18 notes: `pg_stat_io` byte counters are direct columns now; WAL fsync stats
moved from `pg_stat_wal` to `pg_stat_io` (`object='wal'`).
