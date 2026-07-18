# Replica falls behind and dies (no slot, no `wal_keep_size`)

**What:** after downtime the replica fails forever with `requested WAL
segment has already been removed`; only a fresh `pg_basebackup` revives it.
**Why:** without a slot and with `wal_keep_size=0` nothing tells the primary
to keep WAL for a disconnected replica.
**Fix:** a physical slot per replica plus `max_slot_wal_keep_size`, or a WAL
archive with `restore_command`.

```bash
docker compose up -d       # first start: replica runs pg_basebackup, wait ~30s
docker compose exec -T postgres.primary psql -U postgres -c "SELECT count(*) FROM pg_stat_replication;"   # wait until 1
docker compose stop postgres.replica
docker compose exec -T postgres.primary psql -U postgres -f /stand/churn.sql   # ~600MB WAL; checkpoints recycle the segments
docker compose start postgres.replica && sleep 8
docker compose logs postgres.replica 2>&1 | grep -m1 "has already been removed"
docker compose exec -T postgres.primary psql -U postgres -c "SELECT count(*) FROM pg_stat_replication;"   # 0 — dead for good, only a fresh basebackup helps
docker compose down -v
```

Dashboard: **http://localhost:3219/d/pg-replication**
