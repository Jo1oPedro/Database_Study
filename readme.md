A = Atomicity;
C = Consistency;
I = Isolation;
D = Durability;

Amoticity and consistency are directly linked.
Imagine two steps: an update to an origin account and an update to a target account. If for any reason
an error occurs in the second update, the whole process is undone to guarantee data consistency. This is called atomicity
So atomicity and consistency are directly linked.

Transactions are the synonymous of atomicity in the sgbd world.

https://www.devmedia.com.br/transacoes-no-postgresql-niveis-de-isolamento/32464