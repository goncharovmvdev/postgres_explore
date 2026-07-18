# Unindexed foreign key

**What:** deleting 10 childless customers takes ~0.5s because the FK trigger
seq-scans 2M `orders` rows per parent; with an index the delete is sub-ms.
**Why:** postgres auto-indexes only the referenced side of a FK, and every
parent DELETE/key-UPDATE must check for child rows.
**Fix:** index FK columns — `CREATE INDEX ON orders (customer_id);`

```bash
docker compose up -d       # initdb loads 2M rows (~25s)
docker compose exec -T postgres psql -U postgres \
  -c "BEGIN; EXPLAIN ANALYZE DELETE FROM customers WHERE id BETWEEN 19001 AND 19010; ROLLBACK;" \
  -c "CREATE INDEX ON orders (customer_id);"
# new session on purpose: the FK check plan is cached per session
docker compose exec -T postgres psql -U postgres \
  -c "BEGIN; EXPLAIN ANALYZE DELETE FROM customers WHERE id BETWEEN 19001 AND 19010; ROLLBACK;"
docker compose down -v
```

Dashboard: **http://localhost:3228/d/pg-schema**
