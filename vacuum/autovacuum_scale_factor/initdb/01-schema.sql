CREATE EXTENSION IF NOT EXISTS pgstattuple;

CREATE TABLE t (id int PRIMARY KEY, val bigint NOT NULL);
INSERT INTO t SELECT g, 0 FROM generate_series(1, 1000000) g;
CREATE INDEX t_val_idx ON t (val);

ANALYZE t;
