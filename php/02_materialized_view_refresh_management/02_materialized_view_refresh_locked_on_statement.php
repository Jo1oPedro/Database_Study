<?php

declare(strict_types=1);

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

function timeSelect($conn, string $query): float
{
    $start = microtime(true);

    $res = pg_query($conn, $query);
    if($res === false) {
        throw new \Exception("Query failed: " . pg_last_error());
    }

    return microtime(true) - $start;
}

function updateMaterializedView(string $host, string $db, string $user, string $password)
{
    $dbConnection = connect($host, $db, $user, $password);
    $dbConnection2 = connect($host, $db, $user, $password, true);

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Materialized view before new insert into products \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    $sql = "SELECT * FROM products_materialized_view_refresh_locked_on_statements";

    $response = pg_query($dbConnection, $sql);

    print_r(array_last(pg_fetch_all($response))) . PHP_EOL . PHP_EOL;

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Adding new product 'New Product' with price 99 \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    $sql = "INSERT INTO products (name, price) VALUES ('New Product', 99)";

    if(!pg_send_query($dbConnection, $sql)) {
        throw new RuntimeException("Could not insert new product: " . pg_last_error($dbConnection));
    }

    usleep(200_000);

    $sql = "INSERT INTO products (name, price) VALUES ('New Product 2', 99)";

    $waited = timeSelect($dbConnection2, $sql);

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Tempo gasto para inserir o segundo produto: $waited seconds \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Materialized view with fresh data \n";
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    pg_get_result($dbConnection);

    $sql = "SELECT * FROM products_materialized_view_refresh_locked_on_statements";

    $response = pg_query($dbConnection, $sql);

    print_r(array_last(pg_fetch_all($response)));
}

updateMaterializedView($host, $db, $user, $password);