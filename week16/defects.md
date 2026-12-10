# INFOMAN1 Week 16 Defects and Risk Retests

## D1 - Missing database range constraints

- **Symptom:** an application bypass could persist negative stock or a non-positive stock
  movement even though application DTO validation returned 400.
- **Reproduction:** run `INSERT` or `UPDATE` directly in MySQL against `products.stock` or
  `stock_movements.quantity` as an authorized DML account.
- **Expected:** MySQL rejects negative stock and quantity 0/negative with a CHECK constraint.
- **Actual before fix:** `schema-v1.sql` declared no CHECK constraints for these columns.
- **Root cause:** validation existed only at the HTTP/DTO boundary; the schema relied on
  application callers for invariant enforcement.
- **Changed file:** `C:\Users\Maureen Angelo\finals\src\main\resources\schema-v1.sql`
- **Code change:** added `chk_products_stock_nonnegative` and
  `chk_stock_movements_quantity_positive`.
- **Retest:** `mvnw.cmd test` passed 19 tests after the schema edit. Direct MySQL rejection
  is included in `verification.sql` and remains pending live MySQL evidence.
- **Regression risk:** valid stock 0 and positive restock quantities remain allowed.

## D2 - Inventory view omitted from fresh schema

- **Symptom:** a fresh setup could have tables and application mappings but no
  `compro2_finals.inventory_report`, or could require an undocumented separate Week 15 file.
- **Reproduction:** execute only `schema-v1.sql` on a clean MySQL database, then select
  `inventory_report`.
- **Expected:** the fresh schema creates the view and all report prerequisites atomically.
- **Actual before fix:** the view was not included in the fresh schema script.
- **Root cause:** view DDL was maintained in a separate Week 15 script instead of the schema
  setup path.
- **Changed file:** `C:\Users\Maureen Angelo\finals\src\main\resources\schema-v1.sql`
- **Code change:** added `CREATE OR REPLACE SQL SECURITY DEFINER VIEW inventory_report`.
- **Retest:** Maven H2 tests still pass and the view SQL is included in `verification.sql`.
  A real MySQL `SHOW CREATE VIEW` result is pending.
- **Regression risk:** verify base-table grants remain denied to `compro2_report`.

## Additional verified risk

No unhandled defect was invented. The workstation has no `mysql` executable or local account
credentials, so runtime privilege denial and MySQL CHECK/FK behavior are explicitly marked
pending rather than claimed as live evidence.
