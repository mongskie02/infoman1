# INFOMAN1 — Prelim Lab Exam: Neighborhood Tool Library
**Database Name:** `toolshare_prelim`  
**Course:** INFOMAN1 — Relational Database Management

---

## Task 1: Conceptual ERD Specification

### Entities and Attributes
1. **`Member`**: `member_id` (PK), `name`, `phone_number`, `membership_start_date`
2. **`Tool`**: `tool_id` (PK), `name`, `category`, `purchase_date`
3. **`Certification`**: `certification_id` (PK), `title`
4. **`Storage Location`**: `location_code` (PK), `description`

### Relationships and Cardinalities (Crow's Foot Notation)
* **`Member` *borrows* `Tool` ($M:N$):** A member may borrow zero or many tools ($0..N$); a tool may be borrowed by zero or many members over time ($0..N$).
  * **Relationship Attributes:** `borrow_date`, `return_date`
* **`Member` *completes* `Certification` ($M:N$):** A member can complete zero or many certifications ($0..N$); a certification can be completed by zero or many members ($0..N$).
  * **Relationship Attribute:** `completion_date`
* **`Tool` *requires* `Certification` ($M:N$):** A tool may require zero or many certifications ($0..N$); a certification may apply to zero or many tools ($0..N$).
* **`Storage Location` *holds* `Tool` ($1:N$):** A storage location can hold zero or many tools ($0..N$). Each tool **must** belong to exactly one storage location ($1..1$, mandatory total participation).

---

## Task 2: Logical ERD & Relational Schema

### M:N Relationship Resolutions into Junction Tables
1. **`borrowing`** (Resolves `Member` $M:N$ `Tool`):
   * Composite Primary Key: `(member_id, tool_id, borrow_date)`
   * Attributes: `return_date`
2. **`member_certification`** (Resolves `Member` $M:N$ `Certification`):
   * Composite Primary Key: `(member_id, certification_id)`
   * Attributes: `completion_date`
3. **`tool_certification`** (Resolves `Tool` $M:N$ `Certification`):
   * Composite Primary Key: `(tool_id, certification_id)`

### Relational Schema (Standard Notation)
* **`storage_location`** (<u>location_code</u>, description)
* **`member`** (<u>member_id</u>, name, phone_number, membership_start_date)
* **`certification`** (<u>certification_id</u>, title)
* **`tool`** (<u>tool_id</u>, name, category, purchase_date, location_code [FK])
* **`borrowing`** (<u>member_id [FK], tool_id [FK], borrow_date</u>, return_date)
* **`member_certification`** (<u>member_id [FK], certification_id [FK]</u>, completion_date)
* **`tool_certification`** (<u>tool_id [FK], certification_id [FK]</u>)

---

## Task 3: Data Type Justifications

1. **`location_code` (`VARCHAR(20)`)**:
   * **Justification:** Storage location identifiers (e.g., `"Shelf A3"`, `"Pegboard B1"`) are human-readable alphanumeric string codes rather than simple numeric surrogate keys. `VARCHAR(20)` accurately represents these short strings without wasting storage space.
2. **`borrow_date` / `return_date` / `membership_start_date` / `completion_date` (`DATE`)**:
   * **Justification:** The specification requires tracking calendar dates without specifying exact times of day. Using `DATE` consumes only 3 bytes per row compared to `DATETIME` (5 bytes) or `TIMESTAMP` (4 bytes), optimizing storage efficiency.
3. **`return_date` (Nullable `DATE`)**:
   * **Justification:** Active loans have a `NULL` `return_date`. Allowing `NULL` explicitly enforces the business rule that a tool currently on loan has not yet been returned.

---

## Task 5: Debug a Cross-Week Mismatch

### 1. Schema & Design Explanation
The erroneous query:
```sql
SELECT borrow_date, return_date
FROM borrowing
WHERE member_name = 'Maria Santos';