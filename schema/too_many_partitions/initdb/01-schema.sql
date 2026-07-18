CREATE TABLE events (
  id  int NOT NULL,
  val int NOT NULL
) PARTITION BY RANGE (id);

DO $$
BEGIN
  FOR i IN 0..999 LOOP
    EXECUTE format(
      'CREATE TABLE events_p%s PARTITION OF events FOR VALUES FROM (%s) TO (%s)',
      i, i * 1000, (i + 1) * 1000);
  END LOOP;
END $$;

CREATE TABLE events_plain (
  id  int NOT NULL,
  val int NOT NULL
);

INSERT INTO events       SELECT g, g % 100 FROM generate_series(0, 999999) g;
INSERT INTO events_plain SELECT g, g % 100 FROM generate_series(0, 999999) g;

CREATE INDEX ON events (id);        -- becomes 1000 per-partition indexes
CREATE INDEX ON events_plain (id);

ANALYZE events_plain;
