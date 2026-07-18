CREATE TABLE events (
  id     serial PRIMARY KEY,
  status text   NOT NULL,
  pad    text   NOT NULL
);

INSERT INTO events (status, pad)
SELECT CASE WHEN g <= 1000 THEN 'error' ELSE 'ok' END,
       repeat('x', 100)
FROM generate_series(1, 2000000) g;

ANALYZE events;
