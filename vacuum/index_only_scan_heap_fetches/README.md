# Index Only Scan that isn't: `Heap Fetches` on an unvacuumed table

**What:** an Index Only Scan on a freshly loaded table reports `Heap Fetches:
1000000` and runs ~2x slower than the same plan after `VACUUM` with
`Heap Fetches: 0`.
**Why:** the heap check is skipped only for pages the visibility map marks
all-visible, and only (auto)vacuum builds the VM.
**Fix:** VACUUM after bulk loads and let autovacuum keep up — vacuum serves
reads too.

```bash
docker compose up -d       # initdb loads 4M rows (~30s)
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT relallvisible, relpages FROM pg_class WHERE relname = 'readings';
EXPLAIN ANALYZE SELECT count(*) FROM readings WHERE sensor BETWEEN 1 AND 250000;  -- Heap Fetches: ~1M
VACUUM readings;
SELECT relallvisible, relpages FROM pg_class WHERE relname = 'readings';
EXPLAIN ANALYZE SELECT count(*) FROM readings WHERE sensor BETWEEN 1 AND 250000;  -- Heap Fetches: 0
SQL
docker compose down -v     # to re-run, recreate the stand
```

Dashboard: **http://localhost:3230/d/pg-vacuum**
