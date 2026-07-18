# `LIKE '%…%'` without a trigram index

**What:** a substring search over 500k documents is a ~35ms Seq Scan; with a
`pg_trgm` GIN index it is a ~1.4ms Bitmap Index Scan, ~25x faster.
**Why:** a btree only helps left-anchored patterns, so a leading `%` forces
reading every row.
**Fix:** `CREATE EXTENSION pg_trgm` + a GIN index with `gin_trgm_ops` on the
column.

```bash
docker compose up -d       # initdb loads 500k rows (~10s)
docker compose exec -T postgres psql -U postgres \
  -c "EXPLAIN ANALYZE SELECT count(*) FROM docs WHERE body LIKE '%abcdef%';"
docker compose exec -T postgres psql -U postgres \
  -c "CREATE EXTENSION pg_trgm;" \
  -c "CREATE INDEX docs_body_trgm ON docs USING gin (body gin_trgm_ops);" \
  -c "EXPLAIN ANALYZE SELECT count(*) FROM docs WHERE body LIKE '%abcdef%';"
docker compose down -v
```

Dashboard: **http://localhost:3237/d/pg-planner**
