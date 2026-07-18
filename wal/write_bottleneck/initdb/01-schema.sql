CREATE TABLE t (id int PRIMARY KEY, payload text);
INSERT INTO t SELECT g, repeat('x', 200) FROM generate_series(1, 500000) g;

ANALYZE;
