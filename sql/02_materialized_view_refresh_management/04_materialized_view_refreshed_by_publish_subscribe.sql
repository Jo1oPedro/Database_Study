SET search_path TO materialized_views

CREATE MATERIALIZED VIEW IF NOT EXISTS
       products_materialized_view_refresh_with_pub_sub
AS
SELECT p.* FROM products p;

CREATE UNIQUE INDEX ON products_materialized_view_refresh_with_pub_sub (id);

-- POSTGRES has a feature called LISTEN/NOTIFY, which allows for asynchronous communication between different sessions or processes.
-- This can be used to implement a publish/subscribe pattern, where one session can "publish" a message to a channel, and others sessions can "subscribe" to that channel and receive the message.
CREATE OR REPLACE FUNCTION notify_refresh_products_materialized_view()
       RETURNS TRIGGER
       LANGUAGE plpgsql
AS $$
    BEGIN
        PERFORM pg_notify('refresh_products_materialized_view_refresh_with_pub_sub', TG_OP);
        RETURN NULL;
    END;
$$;

CREATE TRIGGER trg_notify_refresh_products_materialized_view
    AFTER INSERT OR UPDATE OR DELETE ON products
    FOR EACH STATEMENT
    EXECUTE FUNCTION notify_refresh_products_materialized_view();