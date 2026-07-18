# Autovacuum worker starvation

**What:** given three 4M-row tables 25% deleted plus a hot table with 50k dead
tuples, `autovacuum_max_workers=1` leaves the hot table untouched for minutes
while 6 workers vacuum it within seconds.
**Why:** vacuum-needing tables form a queue, and with too few workers big
tables monopolize them.
**Fix:** scale `autovacuum_max_workers` and the shared
`autovacuum_vacuum_cost_limit` to how many tables get dirty at once.

```bash
docker compose up -d        # initdb loads 3x4M rows per server (~2-4 min)
docker compose exec -T postgres.bad  psql -U postgres -f /stand/backlog.sql &
docker compose exec -T postgres.good psql -U postgres -f /stand/backlog.sql &
wait                        # then watch the dashboard: on bad the hot table waits behind the fat ones
docker compose down -v
```

Dashboard: **http://localhost:3234/d/pg-vacuum**
