# Correlated columns

**What:** `WHERE city=… AND zip=…` is estimated at ~10 rows vs 1000 actual, a
100x underestimate that turns joins into catastrophic Nested Loops.
**Why:** zip determines city, but the planner assumes independence and
multiplies selectivities 1/100 × 1/1000.
**Fix:** `CREATE STATISTICS (dependencies) ON city, zip FROM addresses; ANALYZE;`

```bash
docker compose up -d       # initdb loads 1M rows (~15s)
docker compose exec -T postgres psql -U postgres \
  -c "EXPLAIN ANALYZE SELECT count(*) FROM addresses WHERE city = 'city_5' AND zip = 'zip_57';" \
  -c "CREATE STATISTICS addr_city_zip (dependencies) ON city, zip FROM addresses; ANALYZE addresses;" \
  -c "EXPLAIN ANALYZE SELECT count(*) FROM addresses WHERE city = 'city_5' AND zip = 'zip_57';"
docker compose down -v
```

Dashboard: **http://localhost:3207/d/pg-planner**
