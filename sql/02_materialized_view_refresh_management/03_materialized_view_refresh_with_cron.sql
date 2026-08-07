SET search_path TO materialized_views;

CREATE MATERIALIZED VIEW IF NOT EXISTS
         products_materialized_view_refresh_with_cron
AS
SELECT p.* FROM products p;

CREATE UNIQUE INDEX ON products_materialized_view_refresh_with_cron (id);

-- For the cron to work its necessary to have the pg_cron extension installed and configured on the database
-- Or to configure it on your system.
-- The pg_cron extension allows to schedule jobs to run at specific times or intervals
-- The pg_cron extension is already installed in this project.
CREATE EXTENSION IF NOT EXISTS pg_cron;

SELECT cron.schedule(
       'refresh_products_materialized_view_refresh_with_cron', -- cron name
       '*/1 * * * *', -- every minute
       'REFRESH MATERIALIZED VIEW CONCURRENTLY materialized_views.products_materialized_view_refresh_with_cron;' -- command for the cron to execute
);
