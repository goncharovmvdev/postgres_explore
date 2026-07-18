# TOAST update bloat: appending one byte rewrites 100KB

**What:** appending one character to each 100KB `body` five times grows the
hidden `pg_toast` table ~6x while the main heap stays tiny.
**Why:** TOAST chunks are immutable — any change rewrites all chunks of the
value and leaves the old ones dead.
**Fix:** split hot small fields from big blobs, watch `pg_toast` sizes, and
shrink with `VACUUM FULL`/`pg_repack`.

```bash
docker compose up -d       # initdb loads 500 x 100KB docs (~10s)
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT pg_size_pretty(pg_relation_size('docs')) AS heap,
       pg_size_pretty(pg_relation_size((SELECT reltoastrelid FROM pg_class WHERE relname='docs'))) AS toast;
UPDATE docs SET meta = jsonb_set(meta, '{rev}', '1');    -- small field: TOAST untouched
UPDATE docs SET body = body || 'x';                      -- +1 byte: ALL chunks rewritten
UPDATE docs SET body = body || 'x';
UPDATE docs SET body = body || 'x';
UPDATE docs SET body = body || 'x';
UPDATE docs SET body = body || 'x';
SELECT pg_size_pretty(pg_relation_size('docs')) AS heap,
       pg_size_pretty(pg_relation_size((SELECT reltoastrelid FROM pg_class WHERE relname='docs'))) AS toast;
VACUUM docs;   -- dead chunks become reusable; the file does not shrink
SQL
docker compose down -v     # to re-run, recreate the stand
```

Dashboard: **http://localhost:3233/d/pg-vacuum**
