# The `ORDER BY … LIMIT 1` trap

**What:** "show the latest error" walks the pkey backwards through all 2M
rows in ~170ms; with a `(status, id)` index it is 0.05ms.
**Why:** the planner assumes the 0.05% of errors are spread uniformly over
ids, but every error is old, so the backward scan finds nothing until the end.
**Fix:** an index matching filter+order — `CREATE INDEX ON events (status, id)`.

```bash
docker compose up -d       # initdb loads 2M rows (~20s)
docker compose exec -T postgres psql -U postgres \
  -c "EXPLAIN ANALYZE SELECT * FROM events WHERE status = 'error' ORDER BY id DESC LIMIT 1;" \
  -c "CREATE INDEX ON events (status, id);" \
  -c "EXPLAIN ANALYZE SELECT * FROM events WHERE status = 'error' ORDER BY id DESC LIMIT 1;"
docker compose down -v
```

Dashboard: **http://localhost:3212/d/pg-planner**
