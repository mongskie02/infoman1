# INFOMAN1 Week 16 - Verification Lecture

## Meaningful test choices

1. **Category duplicate test (T7):** the test inputs `"electronics"` and the existing
   `"Electronics"` seed row. It proves the application rejects a case-insensitive duplicate,
   not merely that it rejects exact text. The database unique key supplies the final integrity
   guard.
2. **Post-write rollback test (T11):** the test first changes stock and saves a movement, then
   throws before committing. It is stronger than a simple test of exception handling because it
   verifies both affected tables return to their exact before-state.
3. **Least-privilege report account (T15):** the test separates view read from base-table
   read/write denial. It proves reporting is authorized at the approved object boundary and
   does not accidentally inherit the runtime application's DML privileges.

## Report interpretation

The inventory report joins `products` to `product_categories` and `suppliers`. With seed data,
four products have one category and one supplier each, so the independently hand-calculated
expected result is four rows: USB-C Dock, Wireless Mouse, Desk Lamp, and Notebook Set. Filtering
with `search=USB` should return one row. Filtering with a guaranteed absent value should return
zero rows; a valid empty page is not evidence of a broken join.

The join is not many-to-many, so each product contributes once. `COUNT(*)` and
`COUNT(p.id)` are both 4 in the seed report. `COUNT(DISTINCT p.id)` is also 4. A future
category-count report would require `LEFT JOIN` and `COUNT(p.id)`, not `COUNT(*)`, to preserve
categories with no products and return 0 rather than 1.

## Cross-layer diagnosis

A completed test had the application-side result and an inconsistent SQL row. The trace is:
UI request -> `ProductController` -> `ProductService` -> JPA repository -> MySQL/H2 result ->
HTTP response. The Week 15 evidence initially labeled MySQL captures as pending. The root cause
was missing live MySQL tooling and credentials on this workstation, not application evidence
shaping. The deliverable now separates executed H2 application tests from the pending
real-MySQL commands. It does not present H2 as MySQL constraint verification.

## EXPLAIN and evolution

Run `EXPLAIN` for `inventory_report` and the product name search. The important index candidates
are `products.category_id`, `products.supplier_id`, and `product_categories.name`/a search
index on `products.name`. Foreign keys can benefit from child-side indexes, while a name index
improves a prefix/search query. The seed database is tiny, so a table scan may be reasonable.

An index adds storage, maintenance, and write cost. It should not be added to every column.
The decision should follow production cardinality and repeated query frequency. The existing
primary and unique indexes cover the identity and duplicate-category cases. Additative
migrations must include all required `CHECK` constraints and the inventory view.
