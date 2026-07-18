# Unprepared statements: the parse/plan tax on every call

**What:** a five-relation join doing ~0.05ms of real work runs ~24k tps sent
as plain text and ~57k tps prepared — a 2.4x parse/plan tax.
**Why:** planning a multi-join query costs more than running it, and prepared
statements plan once per session.
**Fix:** use prepared statements — `-M prepared`, `PREPARE`/`EXECUTE`, or the
ORM/driver option; see also [huge_in_list](../huge_in_list/).

```bash
docker compose up -d       # initdb loads the schema (~15s)
docker compose exec -T postgres pgbench -U postgres -n -M simple   -c 8 -j 8 -T 10 -f /stand/workload.pgbench postgres
docker compose exec -T postgres pgbench -U postgres -n -M prepared -c 8 -j 8 -T 10 -f /stand/workload.pgbench postgres
docker compose down -v
```

Dashboard: **http://localhost:3238/d/pg-planner**
