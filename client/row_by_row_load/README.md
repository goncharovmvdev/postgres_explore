# Row-by-row loading vs batch vs COPY

**What:** loading 20k rows one INSERT per transaction runs at ~7k rows/s vs
~10ms for one `INSERT … SELECT` and ~7ms for `COPY`.
**Why:** in autocommit each row pays a WAL fsync commit plus a round trip,
which batches and COPY pay once.
**Fix:** batch the writes; for real loads use `COPY`.

```bash
docker compose up -d
# 1: row-by-row, autocommit (a naive ETL / ORM save() loop)
docker compose exec -T postgres sh -c \
  'echo "INSERT INTO loaded VALUES (1, 1, 1);" > /tmp/one.sql &&
   pgbench -U postgres -n -f /tmp/one.sql -c 1 -t 20000 postgres'
# 2 + 3: one statement, then COPY
docker compose exec -T postgres sh -c \
  'awk "BEGIN { for (i=1;i<=20000;i++) print i\"\t\"i\"\t\"i }" > /tmp/rows.tsv &&
   psql -U postgres -c "\timing on" \
        -c "INSERT INTO loaded SELECT g, g, g FROM generate_series(1, 20000) g;" \
        -c "\copy loaded FROM /tmp/rows.tsv"'
docker compose down -v
```

Dashboard: **http://localhost:3201/d/pg-client**
