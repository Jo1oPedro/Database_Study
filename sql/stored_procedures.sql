DROP SCHEMA IF EXISTS storedProcedures CASCADE;
CREATE SCHEMA IF NOT EXISTS storedProcedures;
SET SEARCH_PATH TO storedProcedures;

https://www.devmedia.com.br/postgresql-stored-procedures-funcoes-em-linguagem-sql/5118

CREATE TABLE contas (
    id serial PRIMARY KEY,
    name text NOT NULL,
    balance bigint NOT NULL,
    user_id integer NOT NULL
);

INSERT INTO contas (name, balance, user_id) VALUES ('conta_1', 1000, 1);
INSERT INTO contas (name, balance, user_id) VALUES ('conta_2', 1000, 2);
INSERT INTO contas (name, balance, user_id) VALUES ('conta_3', 1000, 1);

 -- PROCEDURE TO RETRIEVE AN ACCOUNT OR THROW AN EXCEPTION WHEN NOT FOUNDED
CREATE OR REPLACE FUNCTION id_nome_conta(INTEGER)
        RETURNS TEXT AS $$
            DECLARE
                r record;
            BEGIN
                SELECT INTO r * FROM contas where id = $1;
                IF NOT FOUND THEN
                   RAISE EXCEPTION 'CONTA % not found !', $1;
                END IF;
            RETURN r.nome;
            END;
        $$
        LANGUAGE plpgsql;