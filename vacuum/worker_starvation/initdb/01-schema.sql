CREATE TABLE fat1 (id int PRIMARY KEY, a int NOT NULL, pad text NOT NULL);
CREATE TABLE fat2 (LIKE fat1 INCLUDING ALL);
CREATE TABLE fat3 (LIKE fat1 INCLUDING ALL);
CREATE INDEX ON fat1 (a);
CREATE INDEX ON fat2 (a);
CREATE INDEX ON fat3 (a);

INSERT INTO fat1 SELECT g, g, repeat('x', 100) FROM generate_series(1, 4000000) g;
INSERT INTO fat2 SELECT g, g, repeat('x', 100) FROM generate_series(1, 4000000) g;
INSERT INTO fat3 SELECT g, g, repeat('x', 100) FROM generate_series(1, 4000000) g;

CREATE TABLE hot (id int PRIMARY KEY, v int NOT NULL);
INSERT INTO hot SELECT g, 0 FROM generate_series(1, 50000) g;

ANALYZE;
