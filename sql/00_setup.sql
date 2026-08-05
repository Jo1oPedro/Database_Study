DROP SCHEMA IF EXISTS materialized_views CASCADE;
CREATE SCHEMA materialized_views;
SET search_path TO materialized_views;

CREATE TABLE products (
    id serial PRIMARY KEY,
    name text NOT NULL,
    price bigint NOT NULL
)