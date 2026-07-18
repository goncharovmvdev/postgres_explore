# Extra "just in case" indexes

**What:** a 2M-row insert loads several times slower into a table carrying 7
unused indexes, whose size is multiples of the heap.
**Why:** every INSERT/UPDATE must maintain every index — write amplification
with zero read benefit.
**Fix:** audit `pg_stat_user_indexes` for `idx_scan = 0` on aged stats and
drop dead indexes.

```bash
docker compose up -d
docker compose exec -T postgres psql -U postgres <<'SQL'
\timing on
INSERT INTO events_lean  (a,b,c,d,e,payload) SELECT g,g,g,g,g,'p' FROM generate_series(1,2000000) g;
INSERT INTO events_heavy (a,b,c,d,e,payload) SELECT g,g,g,g,g,'p' FROM generate_series(1,2000000) g;
SELECT relname, pg_size_pretty(pg_relation_size(relid)) AS heap,
       pg_size_pretty(pg_indexes_size(relid)) AS indexes
FROM pg_stat_user_tables WHERE relname LIKE 'events%' ORDER BY relname;
SELECT indexrelname, idx_scan FROM pg_stat_user_indexes WHERE relname = 'events_heavy';
SQL
docker compose down -v
```

Dashboard: **http://localhost:3222/d/pg-schema**
