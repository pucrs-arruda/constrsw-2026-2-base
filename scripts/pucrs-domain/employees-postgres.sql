-- O serviço employees desta entrega persiste no Mongo.
-- O banco PostgreSQL homônimo é resquício: só esvaziamos as tabelas de domínio.
BEGIN;

TRUNCATE TABLE dependents, employees CASCADE;

COMMIT;
