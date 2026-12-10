-- Run identity commands in separate fresh sessions.
-- USER() is the client identity; CURRENT_USER() is MySQL's matched grant account.
SELECT USER() AS client_identity,
       CURRENT_USER() AS matched_account,
       DATABASE() AS selected_database;
SHOW GRANTS;

-- As compro2_app:
-- CREATE TABLE compro2_finals.week15_runtime_probe (id BIGINT);
-- Stop and have the maintainer inspect grants if this unexpectedly succeeds.

-- As compro2_report:
-- SELECT * FROM compro2_finals.inventory_report;
-- SELECT * FROM compro2_finals.products;
-- UPDATE compro2_finals.products SET stock = stock WHERE id = 1;

-- After the maintainer revokes view SELECT, open a fresh report session and run:
-- SELECT * FROM compro2_finals.inventory_report;
-- Then the maintainer restores only view SELECT, reconnects, and reruns it.
