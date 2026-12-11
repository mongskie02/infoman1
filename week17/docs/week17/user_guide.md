# Week 17 user guide

## Sign in

Open `http://localhost:8080/index.html` or the deployed same-origin URL. Enter one of the provisioned READER or MANAGER accounts. An invalid password reports authentication failure; an expired session signs the interface out.

## READER

A READER can:

- Search products by name
- Move through paginated product results
- Open a product's details
- List categories and suppliers

A READER cannot create, edit, patch, delete or restock inventory. Hidden controls and server authorization both apply.

## MANAGER

A MANAGER can perform every READER action plus:

- Create, fully update or patch products
- Delete products
- Create or update categories
- Delete categories that are not referenced by products
- Restock a product through the restock workflow

## Main screens and workflows

**Inventory:** search and pagination at 10 items per page. Use **Reload** after external changes.

**Product form:** complete name, price, category and supplier. Description is optional. Validation messages identify invalid fields.

**Category form:** names must be unique. A category referenced by one or more products cannot be deleted.

**Restock:** select a product and enter quantity greater than zero. A successful restock updates the stock and records a movement. A controlled test failure must leave stock and movement counts unchanged.

**Logout:** use the logout button. Protected inventory disappears immediately and the session is invalidated.
