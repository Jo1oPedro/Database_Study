DROP SCHEMA IF EXISTS functions CASCADE;
CREATE SCHEMA IF NOT EXISTS functions;
SET SEARCH_PATH TO functions;

/**
    CREATE [OR REPLACE] FUNCTION function_name([parameter 1, paramter 2, parameter n])
        RETURNS return_type AS '
            function body;
        '
    LANGUAGE 'SQL';

    -- CREATE FUNCTION - defines the function name and its respective parameters if they exist. Those parameters are internally identified as $1(parameter 1), $2(parameter 2) and etc.
    -- RETURNS - indicates the type of data that the function will return. A function can return a simple data type such as integer, varchar etc. Functions in sql can also return a set of values or a structure with multiple lines.
    -- FUNCTION BODY - defines the logic of the function, always between single quotes.
    -- LANGUAGE SQL - indicates that the function is written in SQL Language.
*/

CREATE TABLE contas (
    id serial PRIMARY KEY,
    name text NOT NULL,
    balance bigint NOT NULL,
    user_id integer NOT NULL
);

INSERT INTO contas (name, balance, user_id) VALUES ('conta_1', 1000, 1);
INSERT INTO contas (name, balance, user_id) VALUES ('conta_2', 1000, 2);
INSERT INTO contas (name, balance, user_id) VALUES ('conta_3', 1000, 1);

-- Returns the increment of the input integer by 1
CREATE FUNCTION incrementar(INTEGER)
    RETURNS INTEGER AS '
        SELECT $1 + +1;
    '
    LANGUAGE SQL;

-- To use that function you need to select it like that:
SELECT incrementar(1); -- This will return 2

-- Returns the number of accounts a user has
CREATE FUNCTION nContas(INTEGER)
    RETURNS INT8 AS '
        SELECT COUNT(*) FROM contas WHERE user_id = $1;
    '
    LANGUAGE SQL;

SELECT nContas(1); -- This will return 2

-- INSERT a new conta and return the id of the new conta created
CREATE FUNCTION insert_conta(VARCHAR(30), INTEGER, INTEGER)
    RETURNS INT8 AS '
        INSERT INTO contas(name, balance, user_id) VALUES ($1, $2, $3);
        SELECT CURRVAL(''contas_id_seq'');
    '
    LANGUAGE SQL;

SELECT FUNCTION insert_conta('conta_4', 1000, 1); -- This will return the id of the new conta created

-- RETURN A SET OF ROWS
CREATE FUNCTION conjunto_contas()
    RETURNS SETOF INTEGER AS '
        SELECT id FROM contas;
    '
    LANGUAGE SQL;

select conjunto_contas(); -- This will return a set of rows with the ids of the contas

-- It's also possible to return a set of rows with multiple columns, defining the return type as a table
CREATE FUNCTION conjunto_contas_completo()
    RETURNS SETOF contas AS '
        SELECT * FROM contas
    '
    LANGUAGE SQL;

select conjunto_contas_completo(); -- This will return a set of rows with all the columns of the contas table

-- its also possible to select one of the columns of the table
SELECT name FROM conjunto_contas_completo(); -- This will return a set of rows with the names of the contas