CREATE TABLE events (
  day int NOT NULL,
  val int NOT NULL
) PARTITION BY LIST (day);

DO $$
BEGIN
  FOR i IN 1..300 LOOP
    EXECUTE format('CREATE TABLE events_d%s PARTITION OF events FOR VALUES IN (%s)', i, i);
  END LOOP;
END $$;

INSERT INTO events
SELECT 1 + (g % 300), g FROM generate_series(1, 7500000) g;

ANALYZE events;
