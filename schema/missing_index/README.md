# Missing index

**What:** filtering `orders` by unindexed `customer_id` Seq Scans 3M rows and
~30ms of CPU instead of a sub-ms index scan.
**Why:** without an index the only way to find matches is to read every row.
**Fix:** `CREATE INDEX ON orders (customer_id);`

```bash
docker compose up -d       # initdb loads 3M rows (~30s)
docker compose exec -T postgres psql -U postgres \
  -c "EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 42;" \
  -c "CREATE INDEX ON orders (customer_id);" \
  -c "EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 42;"
docker compose down -v
```

Dashboard: **http://localhost:3225/d/pg-schema**
