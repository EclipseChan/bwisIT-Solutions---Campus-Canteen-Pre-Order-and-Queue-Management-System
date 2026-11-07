-- Restricts CONNECT on the canteen database only. Other databases on the
-- cluster are not touched (G2-INC5), so existing users, the postgres
-- maintenance database and other applications keep working.
-- Run as a PostgreSQL superuser, connected to postgres, and supply:
--   psql ... -v target_db=canteen_db -f 07-security-restrictions.sql
-- Before running, confirm the canteen roles are the only accounts that need
-- to connect to :target_db. Rollback: GRANT CONNECT ON DATABASE <db> TO PUBLIC;

SELECT format('REVOKE CONNECT ON DATABASE %I FROM PUBLIC', :'target_db') \gexec
SELECT format(
    'REVOKE CONNECT ON DATABASE %I FROM canteen_app, canteen_readonly, canteen_app_grp, canteen_readonly_grp',
    :'target_db') \gexec
SELECT format(
    'GRANT CONNECT ON DATABASE %I TO canteen_admin, canteen_app, canteen_readonly',
    :'target_db') \gexec
