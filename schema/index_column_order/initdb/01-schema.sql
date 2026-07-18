CREATE TABLE events (
  tenant int  NOT NULL,
  ts     int  NOT NULL,
  pad    text NOT NULL
);

INSERT INTO events
SELECT 1 + (g % 1000), g, repeat('x', 60) FROM generate_series(1, 3000000) g;

CREATE INDEX events_ts_tenant_idx ON events (ts, tenant);
ANALYZE events;
