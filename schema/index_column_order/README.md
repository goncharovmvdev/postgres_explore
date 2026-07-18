# Composite index in the wrong column order

**What:** with a `(ts, tenant)` index `WHERE tenant = 7` Seq Scans 3M rows,
while the same index as `(tenant, ts)` answers in a fraction of a millisecond.
**Why:** a btree can only be entered through a leading-column condition, so
equality columns go first and range columns last.
**Fix:** order composite indexes as equality → range:
`CREATE INDEX ON events (tenant, ts)`.

```bash
docker compose up -d       # initdb loads 3M rows (~30s)
docker compose exec -T postgres psql -U postgres <<'SQL'
EXPLAIN ANALYZE SELECT count(*) FROM events WHERE tenant = 7;                    -- Seq Scan
EXPLAIN ANALYZE SELECT count(*) FROM events WHERE tenant = 7 AND ts > 2700000;   -- crawls the range
CREATE INDEX events_tenant_ts_idx ON events (tenant, ts);
EXPLAIN ANALYZE SELECT count(*) FROM events WHERE tenant = 7;
EXPLAIN ANALYZE SELECT count(*) FROM events WHERE tenant = 7 AND ts > 2700000;
DROP INDEX events_tenant_ts_idx;   -- so the repro is re-runnable
SQL
docker compose down -v
```

Dashboard: **http://localhost:3224/d/pg-schema**
