# PostgreSQL locks & contention

Nine stands, one locking problem each.

| Subfolder | Problem | Dashboard |
|---|---|---|
| [row_level](row_level/) | a crowd of sessions fighting over one row | http://localhost:3020/d/locks-row-level |
| [table_level](table_level/) | DDL takes AccessExclusiveLock on the whole table | http://localhost:3021/d/locks-table-level |
| [deadlocks](deadlocks/) | two transactions in opposite order, a wait cycle | http://localhost:3022/d/locks-deadlocks |
| [heavyweight](heavyweight/) | writers queue behind an `EXCLUSIVE` holder | http://localhost:3023/d/locks-heavyweight |
| [lwlock](lwlock/) | a storm of tiny writes fighting over WAL/buffer LWLocks | http://localhost:3024/d/locks-lwlock |
| [buffer_pin](buffer_pin/) | a cursor pins a page, `VACUUM FREEZE` waits | http://localhost:3025/d/locks-buffer-pin |
| [lock_queue](lock_queue/) | DDL without `lock_timeout` — SELECTs queue behind the ALTER | http://localhost:3204/d/pg-locks |
| [create_index_not_concurrently](create_index_not_concurrently/) | plain `CREATE INDEX` stalls writes to 0 tps | http://localhost:3202/d/pg-locks |
| [full_table_rewrite](full_table_rewrite/) | `ALTER COLUMN TYPE` — rewrite under AccessExclusiveLock | http://localhost:3203/d/pg-locks |

```bash
cd row_level
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -n -c 9 -j 4 -T 30 -f /stand/holder.pgbench@1 -f /stand/waiter.pgbench@20 postgres
docker compose down -v
```

**Heavyweight** locks are visible in `pg_locks`; **LWLock** (shared-memory
latches) only as `wait_event_type='LWLock'` in `pg_stat_activity`. Who blocks
whom:

```sql
SELECT w.pid AS waiting, w.query AS waiting_query,
       l.pid AS blocking, l.query AS blocking_query
FROM pg_stat_activity w
JOIN pg_stat_activity l ON l.pid = ANY(pg_blocking_pids(w.pid))
WHERE cardinality(pg_blocking_pids(w.pid)) > 0;
```
