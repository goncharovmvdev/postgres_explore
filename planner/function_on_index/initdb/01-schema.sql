CREATE TABLE users (
  id    bigserial PRIMARY KEY,
  email text NOT NULL
);

INSERT INTO users (email)
SELECT 'user' || g || '@example.com' FROM generate_series(1, 2000000) g;

CREATE INDEX users_email_idx ON users (email);
ANALYZE users;
