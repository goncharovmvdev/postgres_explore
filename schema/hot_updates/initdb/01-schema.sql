CREATE TABLE counters_hot (
  id  int  PRIMARY KEY,
  val int  NOT NULL,
  pad text NOT NULL
) WITH (fillfactor = 90);

CREATE TABLE counters_idx (
  id  int  PRIMARY KEY,
  val int  NOT NULL,
  pad text NOT NULL
) WITH (fillfactor = 90);

INSERT INTO counters_hot SELECT g, 0, repeat('x', 100) FROM generate_series(1, 200000) g;
INSERT INTO counters_idx SELECT g, 0, repeat('x', 100) FROM generate_series(1, 200000) g;

CREATE INDEX counters_idx_val ON counters_idx (val);

ANALYZE counters_hot;
ANALYZE counters_idx;
