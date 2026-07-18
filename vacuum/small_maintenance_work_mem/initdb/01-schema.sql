CREATE TABLE big (
  id int  PRIMARY KEY,
  a  text NOT NULL,
  b  text NOT NULL
);

INSERT INTO big SELECT g, md5(g::text), md5((g + 7)::text) FROM generate_series(1, 4000000) g;

CREATE INDEX big_a_idx ON big (a);
CREATE INDEX big_b_idx ON big (b);
ANALYZE big;
