CREATE TABLE accounts (
  id  serial PRIMARY KEY,
  val int    NOT NULL,
  pad text   NOT NULL
);

INSERT INTO accounts (val, pad)
SELECT g, md5(g::text) FROM generate_series(1, 4000000) g;

ANALYZE accounts;
