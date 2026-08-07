<?php

declare(strict_types=1);

$host = getenv("DB_HOST") ?: "postgres";
$db = getenv("DB_NAME") ?: "appdb";
$user = getenv("DB_USER") ?: "admin";
$password = getenv("DB_PASS") ?: "admin";

function connect(string $host, string $db, string $user, string $password)
{
    $conn = pg_connect(
        "host=$host dbname=$db user=$user password=$password",
    );

    if($conn === false) {
        die("Connection failed: " . pg_last_error());
    }
    echo "Connected successfully\n";

    pg_query($conn, "SET search_path TO materialized_views");

    return $conn;
}

function updateMaterializedView(string $host, string $db, string $user, string $password)
{
    $dbConnection = connect($host, $db, $user, $password);

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Materialized view before new insert into products " . PHP_EOL;
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    $sql = "SELECT * FROM products_materialized_view_refresh_on_statements";

    $response = pg_query($dbConnection, $sql);

    print_r(array_last(pg_fetch_all($response))) . PHP_EOL;

    echo str_repeat("=", 20) . PHP_EOL;
    echo "Adding new product 'New Product' with price 99" . PHP_EOL;
    echo str_repeat("=", 20) . PHP_EOL;

    $sql = "INSERT INTO products (name, price) VALUES ('New Product', 99)";

    pg_query($dbConnection, $sql);

    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;
    echo "Materialized view with fresh data" . PHP_EOL;
    echo str_repeat("=", 20) . PHP_EOL . PHP_EOL;

    $sql = "SELECT * FROM products_materialized_view_refresh_on_statements";

    $response = pg_query($dbConnection, $sql);

    print_r(array_last(pg_fetch_all($response)));
}

updateMaterializedView($host, $db, $user, $password);