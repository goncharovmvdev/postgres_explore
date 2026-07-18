# `ALTER TABLE` that silently rewrites the whole table

**What:** `ALTER COLUMN … TYPE int → bigint` on 3M rows holds
AccessExclusiveLock for seconds, copies the table to ~2x disk and pushes
~800MB through WAL, while `ADD COLUMN … DEFAULT 'x'` is instant.
**Why:** some ALTER forms must rewrite every row, and which ones do is not
obvious.
**Fix:** widen hot tables via new column + batched backfill + rename, or
schedule the rewrite in a window with `lock_timeout`.

```bash
docker compose up -d       # initdb loads 3M rows (~30s)
docker compose exec -T postgres psql -U postgres <<'SQL'
\timing on
SELECT pg_relation_filenode('payments');
ALTER TABLE payments ALTER COLUMN account TYPE bigint;   -- seconds, exclusive lock
SELECT pg_relation_filenode('payments');                 -- new file = full copy
ALTER TABLE payments ADD COLUMN note text DEFAULT 'x';   -- ms, metadata only
SELECT pg_relation_filenode('payments');                 -- unchanged
SQL
docker compose down -v
```

Dashboard: **http://localhost:3203/d/pg-locks**
