SET search_path TO materialized_views;

CREATE MATERIALIZED VIEW IF NOT EXISTS
     products_materialized_view_refresh_locked_on_statements
AS
SELECT p.* FROM products p, pg_sleep(3);

CREATE UNIQUE INDEX ON products_materialized_view_refresh_locked_on_statements (id);

-- In the above case, the materialized view is refreshed on every statement that modifies the underlying data,
-- but as the materialized view is done with an pg_sleep(3) function, it will lock the access for any insert, update or delete statement on the underlying table for at least 3 seconds,
-- which can lead to performance issues and can also cause contention with other queries
CREATE OR REPLACE FUNCTION refresh_products_materialized_view_locked_on_statements()
       RETURNS TRIGGER
       LANGUAGE plpgsql
AS $$
    BEGIN
        REFRESH MATERIALIZED VIEW CONCURRENTLY products_materialized_view_refresh_locked_on_statements;
        RETURN NULL;
    END;
$$;

CREATE TRIGGER trg_refresh_products_materialized_view_locked_on_statements
    AFTER INSERT OR UPDATE OR DELETE ON products
    FOR EACH STATEMENT
    EXECUTE FUNCTION refresh_products_materialized_view_locked_on_statements();

-- An example about that case can be seen on 02_materialized_view_refresh_management/02_materialized_view_refresh_locked_on_statement.php