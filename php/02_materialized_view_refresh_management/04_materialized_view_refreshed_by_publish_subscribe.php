<?php

use PgSql\Connection;

$host = getenv("DB_HOST") ?: "postgres";
$db = getenv("DB_NAME") ?: "appdb";
$user = getenv("DB_USER") ?: "admin";
$password = getenv("DB_PASS") ?: "admin";

function connect(string $host, string $db, string $user, string $password): Connection
{
    $conn = pg_connect(
        "host=$host dbname=$db user=$user password=$password"
    );

    if($conn === false) {
        die("Connection failed: " .  pg_last_error());
    }

    pg_query($conn, "SET search_path TO materialized_views");

    return $conn;
}

function listenAndRefresh(string $host, string $db, string $user, string $password): void
{
    $conn = connect($host, $db, $user, $password);

    pg_query($conn, "LISTEN refresh_products_materialized_view_refresh_with_pub_sub");

    echo "Listening for changes on products... \n";

    while(true) {
        $notify = pg_get_notify($conn, PGSQL_ASSOC);

        if($notify) {
            echo print_r($notify["payload"], true).  " Oi \n";
            echo "Recieved notification: ({$notify['payload']}), refreshing... \n}";
            pg_query(
                $conn,
                "REFRESH MATERIALIZED VIEW CONCURRENTLY products_materialized_view_refresh_with_pub_sub"
            );

            echo "Refreshed  \n";
        }

        usleep(200_000);
    }
}

listenAndRefresh($host, $db, $user, $password);