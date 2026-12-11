# Week 17 API guide

Base URL: same-origin `/` in the supplied deployment. `GET /api/csrf` is public. The remaining `/api/**` resources require authentication.

Session login uses `POST /login` with `application/x-www-form-urlencoded` and CSRF:

```text
X-XSRF-TOKEN: <token>
username=<name>&password=<secret>
```

The CSRF header name is also returned by `/api/csrf`.

## Authentication

| Method | Path | Roles | Success | Failure |
|---|---|---|---:|---|
| GET | `/api/csrf` | Public | 200 token envelope | 403 if CSRF configuration fails |
| POST | `/login` | Public | 200 `{authenticated,username,roles}` | 401 `UNAUTHORIZED` |
| GET | `/api/me` | Reader or Manager | 200 identity | 401 |
| POST | `/logout` | Session | 200 `{authenticated:false}` | 401 if no session |
| GET | `/api/health` | Public | 200 `{status:"UP"}` | 503 infrastructure unavailable |
| GET | `/api/health/db` | Public | 200 `{status:"UP",database:"reachable"}` | 503 `{status:"DOWN",database:"unreachable"}` |

All mutating browser calls require the CSRF header. Missing or invalid CSRF is 403 `FORBIDDEN`.

## Inventory

| Method | Path | Roles | Success |
|---|---|---|---|
| GET | `/api/products?search=&page=0&size=10` | Reader, Manager | 200 Spring page |
| GET | `/api/products/{id}` | Reader, Manager | 200 product |
| POST | `/api/products` | Manager | 201 product |
| PUT | `/api/products/{id}` | Manager | 200 product |
| PATCH | `/api/products/{id}` | Manager | 200 product |
| DELETE | `/api/products/{id}` | Manager | 204 |
| GET | `/api/categories` | Reader, Manager | 200 list |
| POST | `/api/categories` | Manager | 201 category |
| PUT | `/api/categories/{id}` | Manager | 200 category |
| DELETE | `/api/categories/{id}` | Manager | 204 or 409 |
| GET | `/api/suppliers` | Reader, Manager | 200 list |
| POST | `/api/workflows/restock` | Manager | 200 restock response |

Response shapes:

```json
{"id":1,"name":"USB-C Dock","description":"Eight-port aluminium desktop dock","price":2499.00,"stock":0,"category":"Electronics","categoryId":1,"supplier":"Northstar Supply","supplierId":1}
```

Create/update product:

```json
{"name":"Test Dock","description":"Fabricated UAT item","price":150.00,"categoryId":1,"supplierId":1}
```

Restock:

```json
{"productId":1,"quantity":5}
```

Restock response:

```json
{"productId":1,"productName":"USB-C Dock","quantityAdded":5,"stock":5}
```

## Status codes

- `401 UNAUTHORIZED`: anonymous or expired session
- `403 FORBIDDEN`: reader lacks mutation permission or CSRF is missing/invalid
- `404 NOT_FOUND`: requested product/category/supplier was not found
- `409 CONFLICT`: category/product delete would violate domain relationships or duplicate
- `400 VALIDATION_ERROR`: body/field validation failure
- `503`: database health check cannot reach the database
