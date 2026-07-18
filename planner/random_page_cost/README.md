# `random_page_cost=4` on an SSD

**What:** fetching 100k rows by an indexed column Seq Scans all 2M rows plus
a sort; with `random_page_cost=1.1` the index walk is ~2x faster.
**Why:** the HDD-era default prices random reads at 4x sequential, pricing
the ordered Index Scan out of the market.
**Fix:** on SSD/NVMe set `random_page_cost = 1.1`.

```bash
docker compose up -d       # initdb loads 2M rows (~25s)
docker compose exec -T postgres psql -U postgres \
  -c "SELECT count(*) FROM readings;" \
  -c "EXPLAIN ANALYZE SELECT * FROM readings ORDER BY sensor LIMIT 100000;" \
  -c "SET random_page_cost = 1.1; EXPLAIN ANALYZE SELECT * FROM readings ORDER BY sensor LIMIT 100000;"
docker compose down -v
```

Dashboard: **http://localhost:3214/d/pg-planner**
