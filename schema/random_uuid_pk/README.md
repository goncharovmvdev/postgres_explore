# Random UUIDv4 primary keys

**What:** inserting 1M rows with a `gen_random_uuid()` PK vs `uuidv7()` is
~1.6x slower, writes ~40% more WAL, and leaves the PK index ~27% bigger.
**Why:** random keys land on random btree leaves, so pages stay half-empty
and each checkpoint re-logs the whole index as full-page images.
**Fix:** `uuidv7()` / ULID / bigint identity for insert-heavy tables; keep v4
only where unpredictability is required.

```bash
docker compose up -d
docker compose exec -T postgres psql -U postgres -f /stand/reproduce.sql   # ~1 min; compare the INSERT times
docker compose down -v
```

Dashboard: **http://localhost:3226/d/pg-schema**
