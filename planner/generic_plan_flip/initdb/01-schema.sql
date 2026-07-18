CREATE TABLE tickets (
  id     serial PRIMARY KEY,
  tenant int    NOT NULL,
  pad    text   NOT NULL
);

INSERT INTO tickets (tenant, pad)
SELECT CASE WHEN g % 100 = 0 THEN 2 ELSE 1 END,
       repeat('x', 100)
FROM generate_series(1, 1000000) g;

CREATE INDEX tickets_tenant_idx ON tickets (tenant);
ANALYZE tickets;
