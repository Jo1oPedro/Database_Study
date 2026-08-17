DROP SCHEMA IF EXISTS acid_transactions CASCADE;
CREATE SCHEMA acid_transactions;
SET search_path TO acid_transactions;

CREATE TABLE accounts(
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client VARCHAR(255) NOT NULL,
    saldo NUMERIC(15, 2) DEFAULT 0
);

INSERT INTO accounts(client, saldo)
VALUES
('JOAO', 1000),
('PEDRO', 2000)
('CASCATA', 3000),
('MAX', 4000),