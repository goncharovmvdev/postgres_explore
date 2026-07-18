CREATE TABLE docs (
  id   int   PRIMARY KEY,
  meta jsonb NOT NULL,
  body text  NOT NULL
);

INSERT INTO docs
SELECT g, jsonb_build_object('rev', 0), b.body
FROM generate_series(1, 500) g,
     (SELECT string_agg(md5(random()::text), '') AS body
      FROM generate_series(1, 3125)) b;
