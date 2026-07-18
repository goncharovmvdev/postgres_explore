CREATE TABLE events_lean (
  id      serial PRIMARY KEY,
  a int NOT NULL, b int NOT NULL, c int NOT NULL, d int NOT NULL, e int NOT NULL,
  payload text NOT NULL
);

CREATE TABLE events_heavy (
  id      serial PRIMARY KEY,
  a int NOT NULL, b int NOT NULL, c int NOT NULL, d int NOT NULL, e int NOT NULL,
  payload text NOT NULL
);

CREATE INDEX ON events_heavy (a);
CREATE INDEX ON events_heavy (b);
CREATE INDEX ON events_heavy (c);
CREATE INDEX ON events_heavy (d);
CREATE INDEX ON events_heavy (e);
CREATE INDEX ON events_heavy (a, b);
CREATE INDEX ON events_heavy (payload);
