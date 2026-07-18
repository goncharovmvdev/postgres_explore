# Small `maintenance_work_mem`: multi-pass vacuum

**What:** vacuuming 2M dead tuples under `maintenance_work_mem=1MB` reports
`index scans: 4` — ~2x slower, ~4x the page reads — while 256MB gives
`index scans: 1`.
**Why:** when the in-memory dead-TID store fills, vacuum must pause the heap
scan and vacuum every index before resuming.
**Fix:** raise `maintenance_work_mem` / `autovacuum_work_mem` until the log
shows `index scans: 1`.

```bash
docker compose up -d       # initdb loads 4M rows + 3 indexes (~40s)
docker compose exec -T postgres psql -U postgres <<'SQL'
\timing on
DELETE FROM big WHERE id % 2 = 0;
VACUUM (VERBOSE) big;                        -- index scans: 4
INSERT INTO big SELECT g, md5(g::text), md5((g+7)::text) FROM generate_series(2, 4000000, 2) g;
DELETE FROM big WHERE id % 2 = 0;
SET maintenance_work_mem = '256MB';
VACUUM (VERBOSE) big;                        -- index scans: 1
SQL
docker compose down -v
```

Dashboard: **http://localhost:3231/d/pg-vacuum**
