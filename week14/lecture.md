# INFOMAN1 Week 14 - CRUD and Reliable Transactions

## Project continuation

This week continues the product inventory domain used in Week 13. The application repository
is the WEBDEV2 Spring Boot project at `C:\Users\Maureen Angelo\week15` and the stable branch/folder
location is `mongskie02/webdev2`, application folder `week15/`. The principal resources are
`products` and `product_categories`.

## CRUD boundary

- **Product:** list, detail, create, full update, partial update, and delete.
- **Category:** list, detail, create, update, and delete.
- Create/update requests are validated by Jakarta validation and application checks.
- Every lookup for update and delete starts by primary key. Missing IDs return a structured 404.
- Unique and required values have database constraints. JPA and SQL use bound values; no SQL text
  is assembled from form input.
- A category in use by one or more products is deliberately rejected with a conflict response
  because silent category deletion would corrupt product references or hide historical grouping.
- Delete operations inspect expected rows and report missing records instead of returning a false
  success.

## Transactional invariant

The restock business operation changes two rows in two tables:

1. `products.stock` increases by the requested positive quantity.
2. A `stock_movements` row records the product and quantity.

The invariant is that a movement exists for every committed stock increase, and no stock increase
exists without its movement. The transaction therefore begins before the first write, changes the
product and inserts the movement, and commits only after both operations succeed. A controlled
runtime exception after both writes triggers rollback.

The application entry path is:

`POST /api/workflows/restock -> ProductController.restock -> ProductService.restock ->
ProductRepository.findByIdForUpdate -> in-memory product update ->
StockMovementRepository.save -> @Transactional commit/rollback`.

The public service method is reached through Spring's proxy. No same-object self-invocation is used
for the restock transaction. The service is annotated `@Transactional`, and the failure method throws
an uncaught runtime exception, so Spring rolls back instead of suppressing the exception.

## ACID analysis

- **Atomicity:** the product stock and stock-movement insert commit or roll back together.
- **Consistency:** positive quantity validation and foreign keys preserve valid stock and movement
  relationships. The application invariant prevents an orphan movement or stock-only update.
- **Isolation:** `PESSIMISTIC_WRITE` is used to lock the product row until commit or rollback. This
  prevents concurrent restock requests from making stale stock decisions.
- **Durability:** after commit, both InnoDB row changes survive normal application or database
  restart.

## Commit, full rollback, and savepoint

A full rollback restores both the stock value and movement count. It is used for the application
failure path and for `ROLLBACK` after a savepoint test. A savepoint only rolls back statements
executed after the named savepoint; it does not end the transaction. In the SQL demonstration:

1. Update the product name.
2. Create savepoint `after_product_update`.
3. Update the category name.
4. Roll back to the savepoint.
5. Verify the product name remains changed while the category name is restored.
6. Roll back the whole transaction to restore the original product name too.

The savepoint rollback is different from a full rollback: partial rollback preserves work before
the savepoint, while full rollback removes all uncommitted work.

## Concurrency and safe CRUD decisions

The race scenario is simultaneous restocks: one transaction can read old stock and overwrite a
newly committed value. The application prevents this by locking the selected product row with
`PESSIMISTIC_WRITE`. Transactions are short and do not wait for form input. CRUD reads are
separate read-only operations, and update/delete operations locate the row first by primary key.
The category delete policy is explicit and category references are protected by foreign keys.

