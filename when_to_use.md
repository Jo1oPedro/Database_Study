# PostgreSQL Materialized Views

## When to use them

Use a **materialized view** when you need to speed up expensive, slow-running queries on data that does **not** need to be updated frequently.

A materialized view acts as a physical cache on disk for your query results.

## Ideal scenarios

- **Heavy analytical queries** — queries with complex joins and aggregations (`SUM`, `AVG`, `COUNT`) over millions of rows.
- **Frequent multi-table joins** — you regularly join multiple massive tables.
- **Staleness is tolerable** — your application can accept data that is minutes, hours, or a day old.

## When to avoid them

- Your application requires immediate, up-to-the-second data freshness.
- The underlying tables change frequently.
