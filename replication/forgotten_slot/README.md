# Forgotten replication slot fills the disk

**What:** an inactive slot pins `restart_lsn`, so checkpoints recycle no WAL
and `pg_wal` grows by hundreds of MB per minute until the disk fills.
**Why:** a slot promises to keep WAL until its consumer reads it, and with
`max_slot_wal_keep_size=-1` that promise is unlimited.
**Fix:** monitor `pg_replication_slots` and `safe_wal_size`, drop dead slots,
cap retention with `max_slot_wal_keep_size`.

```bash
docker compose up -d
docker compose exec -T postgres psql -U postgres <<'SQL'
SELECT pg_create_physical_replication_slot('forgotten_standby', true);
CREATE TABLE waste (id int, pad text);
INSERT INTO waste SELECT g, repeat('x', 200) FROM generate_series(1, 2000000) g;
DELETE FROM waste; CHECKPOINT;
SELECT pg_size_pretty(sum(size)) AS pg_wal FROM pg_ls_waldir();     -- ~1 GB and growing
SELECT slot_name, active, wal_status,
       pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)) AS retained
FROM pg_replication_slots;
SELECT pg_drop_replication_slot('forgotten_standby');
CHECKPOINT; CHECKPOINT;
SELECT pg_size_pretty(sum(size)) AS pg_wal FROM pg_ls_waldir();     -- back to ~100 MB
SQL
docker compose down -v
```

Dashboard: **http://localhost:3216/d/pg-replication**
