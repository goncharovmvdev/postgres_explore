# Logical replication without a primary key (`REPLICA IDENTITY FULL`)

**What:** 1000 UPDATEs commit in under a second but take ~15 seconds to apply
on the subscriber; with a primary key the same batch applies in ~1s.
**Why:** `REPLICA IDENTITY FULL` makes the apply worker look up each row by
value — without an index that is 1000 single-threaded seq scans of 1M rows.
**Fix:** set a primary key or unique index as `REPLICA IDENTITY` on every
published table; since PG16 a plain btree on identity columns also works.

```bash
docker compose up -d
docker compose exec -T postgres.replica psql -U postgres -c "CREATE SUBSCRIPTION sub CONNECTION 'host=postgres.primary user=postgres password=postgres dbname=postgres' PUBLICATION pub;"
docker compose exec -T postgres.replica psql -U postgres -c "SELECT count(*) FROM items;"   # wait until the 1M-row copy lands
docker compose exec -T postgres.primary psql -U postgres -qc "UPDATE items SET val = val + 1 WHERE id % 1000 = 0;"   # applies ~15s: watch replay lag
docker compose exec -T postgres.replica psql -U postgres -qc "ALTER TABLE items ADD PRIMARY KEY (id);"
docker compose exec -T postgres.primary psql -U postgres -qc "UPDATE items SET val = val + 1 WHERE id % 1000 = 1;"   # applies instantly
docker compose down -v
```

Dashboard: **http://localhost:3240/d/pg-replication**
