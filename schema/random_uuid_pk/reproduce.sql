\timing on
TRUNCATE events_v4, events_v7;

CREATE TEMP TABLE wal0 AS SELECT wal_bytes FROM pg_stat_wal;
CHECKPOINT;
INSERT INTO events_v4 SELECT gen_random_uuid(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v4 SELECT gen_random_uuid(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v4 SELECT gen_random_uuid(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v4 SELECT gen_random_uuid(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v4 SELECT gen_random_uuid(), repeat('x', 40) FROM generate_series(1, 200000);
SELECT pg_size_pretty((SELECT wal_bytes FROM pg_stat_wal) - wal_bytes) AS v4_wal,
       pg_size_pretty(pg_relation_size('events_v4_pkey')) AS v4_pk_index
FROM wal0;
DROP TABLE wal0;

CREATE TEMP TABLE wal0 AS SELECT wal_bytes FROM pg_stat_wal;
CHECKPOINT;
INSERT INTO events_v7 SELECT uuidv7(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v7 SELECT uuidv7(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v7 SELECT uuidv7(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v7 SELECT uuidv7(), repeat('x', 40) FROM generate_series(1, 200000);
CHECKPOINT;
INSERT INTO events_v7 SELECT uuidv7(), repeat('x', 40) FROM generate_series(1, 200000);
SELECT pg_size_pretty((SELECT wal_bytes FROM pg_stat_wal) - wal_bytes) AS v7_wal,
       pg_size_pretty(pg_relation_size('events_v7_pkey')) AS v7_pk_index
FROM wal0;
DROP TABLE wal0;
