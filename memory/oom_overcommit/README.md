# `work_mem` overcommit: the OOM killer vs postgres

**What:** four concurrent `work_mem=256MB` sorts want ~900MB on a 768MB server
— the OOM killer shoots a backend and postgres crash-recovers, while
`work_mem=16MB` spills ~275MB and finishes fine.
**Why:** `work_mem` is a per-sort/per-hash limit taken by every backend at
once, and postgres treats SIGKILL of any backend as corruption and restarts
everything.
**Fix:** budget `work_mem × max expected concurrent sorts < RAM`; raise it
per-session where needed; cap concurrency with a pooler.

```bash
docker compose up -d       # initdb loads 4M rows (~30s)
docker compose exec -T postgres pgbench -U postgres -n -c 4 -t 1 -f /stand/sort.pgbench postgres   # ~900MB vs 768MB: clients die, OOM
docker compose logs postgres 2>&1 | grep -m1 "signal 9"
sleep 10                   # crash recovery
docker compose exec -T postgres pgbench -U postgres -n -c 4 -t 1 -f /stand/spill.pgbench postgres   # same sorts spill and survive
docker compose exec -T postgres psql -U postgres -c "SELECT temp_files, pg_size_pretty(temp_bytes) FROM pg_stat_database WHERE datname = 'postgres';"
docker compose down -v
```

Dashboard: **http://localhost:3241/d/pg-memory**
