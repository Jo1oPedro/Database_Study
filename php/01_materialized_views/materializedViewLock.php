<?php

declare(strict_types=1);

/**
Demonstrates the locking behaviour of REFRESH MATERIALIZED VIEW.

A plain REFRESH takes an ACCESS EXCLUSIVE lock and blocks every reader until
it finishes. REFRESH ... CONCURRENTLY takes a weaker lock and lets readers
keep querying the view.

To show this in a single (synchronous) PHP process we open TWO connections:
    - $refresher fires the slow refresh asynchronously (pg_send_query),
    - $reader then runs a plain SELECT and we measure how long it is blocked.

Run it against the reproducible scenario created by sql/01_materialized_views_lock.sql.
*/

$host = getenv("DB_HOST") ?: "postgres";
$db = getenv("DB_NAME") ?: "appdb";
$user = getenv("DB_USER") ?: "admin";
$password = getenv("DB_PASS") ?: "admin";

function connect(string $host, string $db, string $user, string $password, $force = false) {
    $conn = pg_connect(
        "host=$host dbname=$db user=$user password=$password",
        $force ? PGSQL_CONNECT_FORCE_NEW : 0
    );
    if($conn === false) {
        die("Connection failed: " . pg_last_error());
    }
    echo "Connected successfully\n";

    pg_query($conn, "SET search_path TO materialized_views");

    return $conn;
}

/** Time a simple SELECT on the view; returns the seconds spent (incl. blocking). */
function timeSelect($conn, string $view): float
{
    $start = microtime(true);
    $res = pg_query($conn, "SELECT count(*) FROM {$view}");
    if ($res === false) {
        throw new RuntimeException(pg_last_error($conn));
    }
    return microtime(true) - $start;
}

function refreshMaterializedView(string $host, string $db, string $user, string $password, int $type) {
    $refresher = connect($host, $db, $user, $password);
    $reader = connect($host, $db, $user, $password, force: true);

    $view = match($type) {
        1 => "prodcuts_materialized_view_complete_refresh_slow",
        2 => "products_materialized_view",
        3 => "prodcuts_materialized_view_concurrently_refreshed",
    };

    echo $view . PHP_EOL;

    $sql = "REFRESH MATERIALIZED VIEW" . ($type === 3 ? " CONCURRENTLY" : "") . " $view;";

    echo str_repeat("=", 20);
    echo "Refreshing materialized view";
    echo str_repeat("=", 20) . PHP_EOL;

    if(!pg_send_query($refresher, $sql)) {
        throw new RuntimeException("Could not send refresh: " . pg_last_error($refresher));
    }

    usleep(100_000); // 300 ms So that the refresh can activate the locker before we try to read the view

    $waited = timeSelect($reader, $view);
    echo "Reader was blocked for {$waited} seconds on a plain select" . PHP_EOL;

    if($type === 3) {
        echo "Reader already finished, but we need to wait for the refresh to finish on the materialized view that still has the pg_sleep(3)" . PHP_EOL;
    }

    $res = pg_get_result($refresher);
    if($res !== false && pg_result_error($res)) {
        printf("Refresh failed: %s\n", pg_result_error($res));
    } else {
        echo "Refresh finished.\n" . PHP_EOL;
    }

    pg_close($refresher);
    pg_close($reader);
    echo PHP_EOL;
}

$chosenType = (int) readline("Choose 1 for materialized view with sleep and 2 for materialized view without sleep: ");
echo PHP_EOL;

refreshMaterializedView($host, $db, $user, $password, $chosenType);