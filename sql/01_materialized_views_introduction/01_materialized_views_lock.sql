SET search_path TO materialized_views;

INSERT INTO products (name, price)
SELECT 'product_' || g, (g * 100)
FROM generate_series(1, 5) AS g;

-- A materialized view in pgsql is created as follows --
CREATE MATERIALIZED VIEW IF NOT EXISTS
       products_materialized_view
AS
SELECT * FROM products;
-- Materialized view in pgsql or SQL in general helps to store the result of a query physically,
-- so that it can be queried later without having to re-execute the original query. Allowing for a faster response time for complex queries,
-- especially when the underlying data does not change frequently.

-- However when the underlying date does change, the materialized view needs to be refreshed to reflect the latest data.
-- This can be done using 2 types of refresh
-- First one is a complete refresh, which will re-execute the original query and replace the entire contents of the materialized view with the new results.
-- This can be done using the REFRESH MATERIALIZED VIEW command, which will lock the materialized view and prevent any queries from accessing it until the refresh is complete.
CREATE MATERIALIZED VIEW IF NOT EXISTS
       prodcuts_materialized_view_complete_refresh_slow
AS
SELECT p.* FROM products p, pg_sleep(3);

REFRESH MATERIALIZED VIEW prodcuts_materialized_view_complete_refresh_slow;

-- This approach as said before can lock the materialized view for a long time, especially if the underlying query is complex or the data set is large.
-- This can lead to performance issues and can also cause contention with other queries that are trying to access the materialized view.
-- An example of that problema can be seen by the execution of the script on 01_materialized_views.php with the input "1"