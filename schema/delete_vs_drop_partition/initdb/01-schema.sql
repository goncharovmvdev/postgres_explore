CREATE TABLE logs_plain (
  day int  NOT NULL,
  msg text NOT NULL
);

CREATE TABLE logs_part (
  day int  NOT NULL,
  msg text NOT NULL
) PARTITION BY LIST (day);

CREATE TABLE logs_part_d1 PARTITION OF logs_part FOR VALUES IN (1);
CREATE TABLE logs_part_d2 PARTITION OF logs_part FOR VALUES IN (2);
CREATE TABLE logs_part_d3 PARTITION OF logs_part FOR VALUES IN (3);

INSERT INTO logs_plain SELECT 1 + (g % 3), repeat('x', 100) FROM generate_series(1, 3000000) g;
INSERT INTO logs_part  SELECT 1 + (g % 3), repeat('x', 100) FROM generate_series(1, 3000000) g;

CREATE INDEX ON logs_plain (day);
CREATE INDEX ON logs_part (day);

ANALYZE logs_plain;
