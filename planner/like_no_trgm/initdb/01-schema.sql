CREATE TABLE docs (
  id   serial PRIMARY KEY,
  body text NOT NULL
);

INSERT INTO docs (body)
SELECT md5(g::text) || md5((g * 2)::text) || md5((g * 3)::text)
FROM generate_series(1, 500000) g;

ANALYZE docs;
