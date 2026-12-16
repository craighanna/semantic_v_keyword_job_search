CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS jobs (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  company TEXT NOT NULL,
  description TEXT NOT NULL,
  location TEXT,
  url TEXT NOT NULL UNIQUE,
  skills TEXT[],
  created_at TIMESTAMPTZ DEFAULT NOW(),
  embedding vector(1024)
);

CREATE OR REPLACE FUNCTION immutable_array_to_string(arr text[], sep text)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$ SELECT array_to_string(arr, sep); $$;

ALTER TABLE jobs
ADD COLUMN IF NOT EXISTS search_vector tsvector
GENERATED ALWAYS AS (
  to_tsvector(
    'english',
    coalesce(title, '') || ' ' ||
    coalesce(description, '') || ' ' ||
    coalesce(immutable_array_to_string(skills, ' '), '')
  )
) STORED;

CREATE INDEX IF NOT EXISTS jobs_search_vector_idx
ON jobs USING GIN (search_vector);
