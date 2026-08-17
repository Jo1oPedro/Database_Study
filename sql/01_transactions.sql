-- Initiating and stoping a transaction
/*
BEGIN -- start
-- commands
COMMIT -- confirm
ROLLBACK -- cancel
-- END same action of COMMIT
*/

-- To be able to rollback to points before a rollback, postgresql works with a concept called snapshots
-- Snapshots are kind like "photos" of the actual moment of the bd before starting the transaction
-- For the transaction to be commited its snapshot needs to not conflict with any other data from other transactions

SET SEARCH_PATH TO acid_transactions;

---- TRANSACTIONS WITH ROLLBACK ----
SELECT * FROM accounts where id = 1;
BEGIN;
UPDATE accounts SET SALDO = 120 WHERE id = 1;
rollback;
SELECT * FROM accounts WHERE id = 1;
-- Because of the rollback the data from that transction is not commited, so the data from the table is not updated

---- USING SAVING POINTS ----
BEGIN;
UPDATE accounts SET saldo = 120 WHERE id = 1;
SAVEPOINT savepoint_1;
UPDATE accounts SET saldo = saldo - 1000 WHERE id = 2;
SELECT * FROM accounts WHERE id = 2;
ROLLBACK TO savepoint_1;
SELECT * FROM accounts WHERE id = 2;
COMMIT;
-- BASICALLY the saldo FROM account where id = 1 is updated AND the one from id = 2 not

-- THOSE transactions are useful in standalone enviroments, where we work with only one thread by time without concurrency
-- In scenarios where we have concurrent tasks this all change, as we need to think about how to isolate certain transactions, not allowing a data change in transcation A to affect the execution of transaction B