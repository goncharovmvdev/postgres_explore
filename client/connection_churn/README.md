# Connection churn (no pooler)

**What:** `pgbench -C` with a new connection per transaction does ~3k tps vs
~90k tps with persistent connections, paying ~2ms setup each.
**Why:** every postgres connection is a fork plus full backend initialization.
**Fix:** use a connection pooler such as pgbouncer, or persistent connections.

```bash
docker compose up -d
docker compose exec -T postgres pgbench -U postgres -i -q postgres
docker compose exec -T postgres pgbench -U postgres -n -S -c 8 -j 8 -T 10 postgres
docker compose exec -T postgres pgbench -U postgres -n -S -C -c 8 -j 8 -T 10 postgres
docker compose down -v
```

Dashboard: **http://localhost:3200/d/pg-client**
