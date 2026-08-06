SET search_path TO materialized_views;

CREATE MATERIALIZED VIEW IF NOT EXISTS
       prodcuts_materialized_view_concurrently_refreshed
AS
SELECT p.* FROM products p, pg_sleep(3);

-- A refresh concurrently is a way to refresh a materialized view without locking its access for other queries
-- This is done by creating a new temporary materialized view with the updated data, and then swapping it with the original materialzed view contents
-- For this to happen, the materialized view must have a unique index on it
-- That can be done manually with CREATE INDEX index_name ON table_name (column_name); The index can be single or composite, but it must be unique and not null.

CREATE UNIQUE INDEX ON prodcuts_materialized_view_concurrently_refreshed (id);

REFRESH MATERIALIZED VIEW CONCURRENTLY prodcuts_materialized_view_concurrently_refreshed;

-- The tests for this case can be done on materialized_views.php with the input "3"