SET search_path TO materialized_views;

CREATE MATERIALIZED VIEW IF NOT EXISTS
     products_materialized_view_refresh_on_statements
AS
SELECT * FROM products;

CREATE UNIQUE INDEX ON products_materialized_view_refresh_on_statements (id);

-- That are some ways of updating a materialized view when the underlying data changes
-- The first one is to refresh the materialized view on every statement that modefies the underlying data, this can be done by creating a trigger on the underlying table that will refresh the materialized view after every insert, update or delete statement.
-- The disadvantages of this approach is that it can lead to performance issues, especially when the underlying data changes frequently, as the materialized view will be refreshed on every statement, which can be expensive and can lead to contention with others refreshs that are trying to access the materialized view.
CREATE OR REPLACE FUNCTION refresh_products_materialized_view_on_statements()
       RETURNS TRIGGER
       LANGUAGE plpgsql
AS $$
    BEGIN
        REFRESH MATERIALIZED VIEW CONCURRENTLY products_materialized_view_refresh_on_statements;
        RETURN NULL;
    END;
$$;

CREATE TRIGGER trg_refresh_products_materialized_view_on_statements
    AFTER INSERT OR UPDATE OR DELETE ON products
    FOR EACH STATEMENT
    EXECUTE FUNCTION refresh_products_materialized_view_on_statements();

-- An example about that first case can be seen on 02_materialized_view_refresh_management/01_materialized_view_refresh_on_statements.php