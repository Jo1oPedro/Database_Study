<?php

use PgSql\Connection;

$host = getenv("DB_HOST") ?: "postgres";
$db = getenv("DB_NAME") ?: "appdb";
$user = getenv("DB_USER") ?: "admin";
$password = getenv("DB_PASS") ?: "admin";

function connect(string $host, string $db, string $user, string $password, $force = false): false|Connection
{
    $conn = pg_connect(
        "host=$host dbname=$db user=$user password=$password",
        $force ? PGSQL_CONNECT_FORCE_NEW : 0
    );

    if($conn === false) {
        die("Connection failed: " . pg_last_error());
    }
    echo "Connected successfully\n\n";

    pg_query($conn, "SET search_path TO materialized_views");

    return $conn;
}


function updateMaterializedView(string $host, string $db, string $user, string $password)
{
    $dbConnection = connect($host, $db, $user, $password);

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Materialized view before new insert into products \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    $sql = "SELECT * FROM products_materialized_view_refresh_with_cron";

    $response = pg_query($dbConnection, $sql);

    print_r(array_last(pg_fetch_all($response))) . PHP_EOL . PHP_EOL;

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Adding new product 'New Product99' with price 99 \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    $sql = "INSERT INTO products (name, price) VALUES ('New Product99', 99)";

    pg_query($dbConnection, $sql);

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Materialized view with fresh data \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    sleep(61);

    $sql = "SELECT * FROM products_materialized_view_refresh_with_cron";

    $response = pg_query($dbConnection, $sql);

    print_r(array_last(pg_fetch_all($response)));
}

updateMaterializedView($host, $db, $user, $password);