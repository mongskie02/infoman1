# INFOMAN1 Week 14 Checkpoint

## Repository and application location

- INFOMAN folder: `week14/`
- Week 13 INFOMAN scripts: `C:\Users\Maureen Angelo\week13`
- Product application: `C:\Users\Maureen Angelo\week15`
- Application source: `src/main/java/com/zilpher/webdev2/`
- Application transaction code:
  - `controller/ProductController.java`
  - `service/ProductService.java`
  - `repository/ProductRepository.java`
  - `repository/StockMovementRepository.java`
- Related GitHub application repository: `https://github.com/mongskie02/webdev2.git`
- Branch/folder: continue the Week 13 branch/folder location; this evidence uses the stable
  `week15/` app folder as the application source during implementation.

## Execution order

1. Start from a disposable MySQL database and run `transactions.sql`.
2. Record the before counts and rows.
3. Run the success scenario and inspect products and stock_movements.
4. Run the controlled failure scenario and verify both tables are unchanged.
5. Run savepoint and full-rollback demonstrations.
6. Start the Spring application with MySQL or H2.
7. Run `mvn test`.
8. Inspect `evidence/test-output.txt` and application CRUD evidence.

## CRUD verification

### Products

| Operation | Application evidence |
|---|---|
| List/detail | `GET /api/products`, `GET /api/products/{id}` |
| Create | `POST /api/products` |
| Update | `PUT /api/products/{id}`, `PATCH /api/products/{id}` |
| Delete | `DELETE /api/products/{id}` |

Create, update, and delete operations verify required values and record IDs. Missing rows use 404.
Required and range violations use 400. Duplicate and constraint violations remain guarded by
database constraints.

### Categories

| Operation | Application evidence |
|---|---|
| List/detail | `GET /api/categories`, `GET /api/categories/{id}` |
| Create | `POST /api/categories` |
| Update | `PUT /api/categories/{id}` |
| Delete | `DELETE /api/categories/{id}` |

Deleting a category with one or more products returns a conflict instead of silently removing a
referenced lookup value.

## Transaction verification

The successful application test verifies that one restock increases stock by 5 and adds exactly one
movement. The forced failure test verifies that an exception after both in-memory/database mutations
restores the stock and movement count. The SQL script contains the savepoint and full rollback
proof.

## Source locations

- `lecture.md`: invariant, ACID, rollback, and concurrency analysis.
- `transactions.sql`: executable success, failure, and savepoint scenarios.
- `evidence/test-output.txt`: executed Maven evidence.
- `evidence/application-transaction.txt`: application test evidence.
- `evidence/crud-verification.txt`: CRUD inputs and verification.

