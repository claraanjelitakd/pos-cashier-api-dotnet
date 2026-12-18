# API reference

Base URL: `http://localhost:5235/api/v1` (local run) or the port set in `.env` (Docker).

All endpoints except **register**, **login** and **cekpass** need a JWT in the header:

```http
Authorization: Bearer <token>
```

Without it the API answers `401 Unauthorized`. Every example below is a real response captured from a test run against SQL Server.

The machine-readable spec is in [`openapi.json`](openapi.json) (also served at `/openapi/v1.json` in Development), and the ready-to-run Postman collection is in [`postman/`](postman/).

## Contents

- [Auth & Users](#auth--users)
- [Categories](#categories)
- [Products](#products)
- [Customers](#customers)
- [Employees](#employees)
- [Sales](#sales)
- [Sale Items](#sale-items)

## Auth & Users

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/register` | Public | Register a new user. The password is hashed (SHA-256) before it is stored. |
| `POST` | `/api/v1/login` | Public | Log in and receive a JWT that is valid for 1 hour. The test script stores it in the `token` variable. |
| `GET` | `/api/v1/cekpass/{password}` | Public | Helper that shows the SHA-256 hash of a password (for testing). |
| `GET` | `/api/v1/user` | JWT | List all users. |
| `GET` | `/api/v1/user/{username}` | JWT | Get one user by username. |
| `PUT` | `/api/v1/user` | JWT | Change a user's email and password (the new password is hashed). |
| `DELETE` | `/api/v1/user/{username}` | JWT | Delete a user. |

### `POST /api/v1/register`

Register a new user. The password is hashed (SHA-256) before it is stored.

Request body:

```json
{
  "username": "kasir01",
  "password": "Kasir#2025",
  "email": "kasir01@example.com"
}
```

Response `201`:

```json
{
  "username": "kasir01",
  "password": "ZeoXjB78sq1osyNePNI0KsyCtdOX+RyOtysEQmJRg2U=",
  "email": "kasir01@example.com"
}
```

### `POST /api/v1/login`

Log in and receive a JWT that is valid for 1 hour. The test script stores it in the `token` variable.

Request body:

```json
{
  "username": "kasir01",
  "password": "Kasir#2025"
}
```

Response `200`:

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### `GET /api/v1/cekpass/{password}`

Helper that shows the SHA-256 hash of a password (for testing).

Response `200`:

```json
"Password:Kasir#2025 Hash: ZeoXjB78sq1osyNePNI0KsyCtdOX+RyOtysEQmJRg2U="
```

### `GET /api/v1/user`

List all users.

Response `200`:

```json
[
  {
    "username": "kasir01",
    "password": "ZeoXjB78sq1osyNePNI0KsyCtdOX+RyOtysEQmJRg2U=",
    "email": "kasir01@example.com"
  }
]
```

### `GET /api/v1/user/{username}`

Get one user by username.

Response `200`:

```json
{
  "username": "kasir01",
  "password": "ZeoXjB78sq1osyNePNI0KsyCtdOX+RyOtysEQmJRg2U=",
  "email": "kasir01@example.com"
}
```

### `PUT /api/v1/user`

Change a user's email and password (the new password is hashed).

Request body:

```json
{
  "username": "kasir01",
  "password": "Kasir#2025",
  "email": "kasir01@example.com"
}
```

Response `200`:

```json
{
  "username": "kasir01",
  "password": "CzvDM/2l1JvOTXcatueqDr/VZJVJ99bzrQL+bYasIko=",
  "email": "kasir01@example.com"
}
```

## Categories

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/category` | JWT | Create a category. |
| `GET` | `/api/v1/category` | JWT | List all categories. |
| `GET` | `/api/v1/category/{id}` | JWT | Get one category. Returns 500 with `Category not found.` when the id does not exist. |
| `PUT` | `/api/v1/category` | JWT | Rename a category. |
| `DELETE` | `/api/v1/category/{id}` | JWT | Delete a category (its products are deleted too). |

### `POST /api/v1/category`

Create a category.

Request body:

```json
{
  "categoryName": "Minuman"
}
```

Response `201`:

```json
{
  "categoryID": 1,
  "categoryName": "Minuman"
}
```

### `GET /api/v1/category`

List all categories.

Response `200`:

```json
[
  {
    "categoryID": 1,
    "categoryName": "Minuman"
  }
]
```

### `GET /api/v1/category/{id}`

Get one category. Returns 500 with `Category not found.` when the id does not exist.

Response `200`:

```json
{
  "categoryID": 1,
  "categoryName": "Minuman"
}
```

### `PUT /api/v1/category`

Rename a category.

Request body:

```json
{
  "categoryID": 1,
  "categoryName": "Minuman Dingin"
}
```

Response `200`:

```json
{
  "categoryID": 2,
  "categoryName": "Snack"
}
```

## Products

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/product` | JWT | Create a product in a category. |
| `GET` | `/api/v1/product` | JWT | List all products. |
| `GET` | `/api/v1/product/{id}` | JWT | Get one product with its category. |
| `PUT` | `/api/v1/product` | JWT | Update name, price, stock, category and description. |
| `DELETE` | `/api/v1/product/{id}` | JWT | Delete a product. |

### `POST /api/v1/product`

Create a product in a category.

Request body:

```json
{
  "productName": "Teh Botol 350ml",
  "price": 5500,
  "stock": 120,
  "categoryID": 1,
  "description": "Teh melati dalam botol"
}
```

Response `201`:

```json
{
  "productID": 1,
  "productName": "Teh Botol 350ml",
  "price": 5000,
  "stock": 120,
  "categoryID": 1,
  "description": "Teh melati dalam botol",
  "category": null
}
```

### `GET /api/v1/product`

List all products.

Response `200`:

```json
[
  {
    "productID": 2,
    "productName": "Keripik Kentang 68g",
    "price": 12500.00,
    "stock": 40,
    "categoryID": 2,
    "description": "Rasa original",
    "category": null
  }
]
```

### `GET /api/v1/product/{id}`

Get one product with its category.

Response `200`:

```json
{
  "productID": 1,
  "productName": "Teh Botol 350ml",
  "price": 5000.00,
  "stock": 120,
  "categoryID": 1,
  "description": "Teh melati dalam botol",
  "category": {
    "categoryID": 1,
    "categoryName": "Minuman"
  }
}
```

### `PUT /api/v1/product`

Update name, price, stock, category and description.

Request body:

```json
{
  "productID": 1,
  "productName": "Teh Botol 350ml",
  "price": 5500,
  "stock": 110,
  "categoryID": 1,
  "description": "Teh melati dalam botol"
}
```

Response `200`:

```json
{
  "productID": 1,
  "productName": "Teh Botol 350ml",
  "price": 5500,
  "stock": 110,
  "categoryID": 1,
  "description": "Teh melati dalam botol",
  "category": {
    "categoryID": 1,
    "categoryName": "Minuman"
  }
}
```

## Customers

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/customer` | JWT | Create a customer. |
| `GET` | `/api/v1/customer` | JWT | List all customers. |
| `GET` | `/api/v1/customer/{id}` | JWT | Get one customer. |
| `PUT` | `/api/v1/customer` | JWT | Update a customer's contact details. |
| `DELETE` | `/api/v1/customer/{id}` | JWT | Delete a customer (their sales are deleted too). |

### `POST /api/v1/customer`

Create a customer.

Request body:

```json
{
  "name": "Budi Santoso",
  "phoneNumber": "081234567890",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

Response `201`:

```json
{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567890",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

### `GET /api/v1/customer`

List all customers.

Response `200`:

```json
[
  {
    "customerID": 1,
    "name": "Budi Santoso",
    "phoneNumber": "081234567890",
    "email": "budi@example.com",
    "address": "Jl. Kaliurang Km 5, Yogyakarta"
  }
]
```

### `GET /api/v1/customer/{id}`

Get one customer.

Response `200`:

```json
{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567890",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

### `PUT /api/v1/customer`

Update a customer's contact details.

Request body:

```json
{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567899",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

Response `200`:

```json
{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567899",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

## Employees

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/employee` | JWT | Create an employee. |
| `GET` | `/api/v1/employee` | JWT | List all employees. The test script stores the newest employee id. |
| `GET` | `/api/v1/employee/{id}` | JWT | Get one employee. |
| `PUT` | `/api/v1/employee` | JWT | Update name, position and phone number. |
| `DELETE` | `/api/v1/employee/{id}` | JWT | Delete an employee. |

### `POST /api/v1/employee`

Create an employee.

Request body:

```json
{
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Kasir"
}
```

Response `201`:

```json
{
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Kasir"
}
```

### `GET /api/v1/employee`

List all employees. The test script stores the newest employee id.

Response `200`:

```json
[
  {
    "employeeID": 1,
    "name": "Sari Wulandari",
    "phoneNumber": "082233445566",
    "email": "sari@example.com",
    "position": "Kasir"
  }
]
```

### `GET /api/v1/employee/{id}`

Get one employee.

Response `200`:

```json
{
  "employeeID": 1,
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Kasir"
}
```

### `PUT /api/v1/employee`

Update name, position and phone number.

Request body:

```json
{
  "employeeID": 1,
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Supervisor"
}
```

Response `200`:

```json
{
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Supervisor"
}
```

## Sales

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/sale` | JWT | Create a sale (the transaction header) for a customer. |
| `GET` | `/api/v1/sale` | JWT | List sale headers. |
| `GET` | `/api/v1/sale/{id}` | JWT | Get one sale with its customer. |
| `PUT` | `/api/v1/sale` | JWT | Update the date, total and customer of a sale. |
| `GET` | `/api/v1/sale/all` | JWT | All sales with customer, line items, products and categories. |
| `GET` | `/api/v1/sale/invoice/{id}` | JWT | Full invoice for one sale. Returns 404 when the sale does not exist. |
| `DELETE` | `/api/v1/sale/{id}` | JWT | Delete a sale and its remaining items. |

### `POST /api/v1/sale`

Create a sale (the transaction header) for a customer.

Request body:

```json
{
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 11000,
  "customerId": 1
}
```

Response `201`:

```json
{
  "saleID": 1,
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 36000,
  "customerId": 1
}
```

### `GET /api/v1/sale`

List sale headers.

Response `200`:

```json
[
  {
    "saleID": 1,
    "saleDate": "2025-06-13T10:30:00",
    "totalAmount": 36000.00,
    "customerId": 1,
    "customer": null
  }
]
```

### `GET /api/v1/sale/{id}`

Get one sale with its customer.

Response `200`:

```json
{
  "saleID": 1,
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 36000.00,
  "customerId": 1,
  "customer": {
    "customerID": 1,
    "name": "Budi Santoso",
    "phoneNumber": "081234567899",
    "email": "budi@example.com",
    "address": "Jl. Kaliurang Km 5, Yogyakarta"
  }
}
```

### `PUT /api/v1/sale`

Update the date, total and customer of a sale.

Request body:

```json
{
  "saleID": 1,
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 16500,
  "customerId": 1
}
```

Response `200`:

```json
{
  "saleID": 1,
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 41500,
  "customerId": 1,
  "customer": {
    "customerID": 1,
    "name": "Budi Santoso",
    "phoneNumber": "081234567899",
    "email": "budi@example.com",
    "address": "Jl. Kaliurang Km 5, Yogyakarta"
  }
}
```

### `GET /api/v1/sale/all`

All sales with customer, line items, products and categories.

Response `200`:

```json
[
  {
    "saleID": 1,
    "saleDate": "2025-06-13T10:30:00",
    "totalAmount": 41500.00,
    "customerId": 1,
    "customer": {
      "customerID": 1,
      "name": "Budi Santoso",
      "phoneNumber": "081234567899",
      "email": "budi@example.com",
      "address": "Jl. Kaliurang Km 5, Yogyakarta"
    },
    "saleItems": [
      {
        "saleItemID": 1,
        "saleID": 1,
        "productID": 1,
        "quantity": 3,
        "price": 5500.00,
        "product": {
          "productID": 1,
          "productName": "Teh Botol 350ml",
          "price": 5500.00,
          "stock": 110,
          "categoryID": 1,
          "description": "Teh melati dalam botol",
          "category": {
            "categoryID": 1,
            "categoryName": "Minuman"
          }
        }
      },
      {
        "saleItemID": 2,
        "saleID": 1,
        "productID": 2,
        "quantity": 2,
        "price": 12500.00,
        "product": {
          "productID": 2,
          "productName": "Keripik Kentang 68g",
          "price": 12500.00,
          "stock": 40,
          "categoryID": 2,
          "description": "Rasa original",
          "category": {
            "categoryID": 2,
            "categoryName": "Snack"
          }
        }
      }
    ]
  }
]
```

### `GET /api/v1/sale/invoice/{id}`

Full invoice for one sale. Returns 404 when the sale does not exist.

Response `200`:

```json
{
  "saleID": 1,
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 41500.00,
  "customerId": 1,
  "customer": {
    "customerID": 1,
    "name": "Budi Santoso",
    "phoneNumber": "081234567899",
    "email": "budi@example.com",
    "address": "Jl. Kaliurang Km 5, Yogyakarta"
  },
  "saleItems": [
    {
      "saleItemID": 1,
      "saleID": 1,
      "productID": 1,
      "quantity": 3,
      "price": 5500.00,
      "product": {
        "productID": 1,
        "productName": "Teh Botol 350ml",
        "price": 5500.00,
        "stock": 110,
        "categoryID": 1,
        "description": "Teh melati dalam botol",
        "category": {
          "categoryID": 1,
          "categoryName": "Minuman"
        }
      }
    },
    {
      "saleItemID": 2,
      "saleID": 1,
      "productID": 2,
      "quantity": 2,
      "price": 12500.00,
      "product": {
        "productID": 2,
        "productName": "Keripik Kentang 68g",
        "price": 12500.00,
        "stock": 40,
        "categoryID": 2,
        "description": "Rasa original",
        "category": {
          "categoryID": 2,
          "categoryName": "Snack"
        }
      }
    }
  ]
}
```

## Sale Items

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/saleitem` | JWT | Add a product line to a sale. |
| `GET` | `/api/v1/saleitem` | JWT | List all sale items, newest first, with their sale and product. |
| `GET` | `/api/v1/saleitem/{id}` | JWT | Get one sale item. |
| `PUT` | `/api/v1/saleitem` | JWT | Change the product, quantity or price of a line. |
| `DELETE` | `/api/v1/saleitem/{id}` | JWT | Remove a line from a sale. |

### `POST /api/v1/saleitem`

Add a product line to a sale.

Request body:

```json
{
  "saleID": 1,
  "productID": 1,
  "quantity": 2,
  "price": 5500
}
```

Response `201`:

```json
{
  "saleItemID": 1,
  "sale": null,
  "product": null,
  "price": 5500,
  "quantity": 2
}
```

### `GET /api/v1/saleitem`

List all sale items, newest first, with their sale and product.

Response `200`:

```json
[
  {
    "saleItemID": 2,
    "sale": {
      "saleID": 1,
      "saleDate": "2025-06-13T10:30:00",
      "totalAmount": 36000.00,
      "customerId": 1
    },
    "product": {
      "productID": 2,
      "productName": "Keripik Kentang 68g",
      "price": 12500.00,
      "stock": 40,
      "categoryID": 2,
      "description": "Rasa original",
      "category": null
    },
    "price": 12500.00,
    "quantity": 2
  }
]
```

### `GET /api/v1/saleitem/{id}`

Get one sale item.

Response `200`:

```json
{
  "saleItemID": 1,
  "sale": {
    "saleID": 1,
    "saleDate": "2025-06-13T10:30:00",
    "totalAmount": 36000.00,
    "customerId": 1
  },
  "product": {
    "productID": 1,
    "productName": "Teh Botol 350ml",
    "price": 5500.00,
    "stock": 110,
    "categoryID": 1,
    "description": "Teh melati dalam botol",
    "category": null
  },
  "price": 5500.00,
  "quantity": 2
}
```

### `PUT /api/v1/saleitem`

Change the product, quantity or price of a line.

Request body:

```json
{
  "saleItemID": 1,
  "saleID": 1,
  "productID": 1,
  "quantity": 3,
  "price": 5500
}
```

Response `200`:

```json
{
  "saleItemID": 1,
  "sale": {
    "saleID": 1,
    "saleDate": "2025-06-13T10:30:00",
    "totalAmount": 36000.00,
    "customerId": 1
  },
  "product": {
    "productID": 1,
    "productName": "Teh Botol 350ml",
    "price": 5500.00,
    "stock": 110,
    "categoryID": 1,
    "description": "Teh melati dalam botol",
    "category": null
  },
  "price": 5500,
  "quantity": 3
}
```

## Status codes

| Code | When |
| --- | --- |
| `200 OK` | Read or update succeeded. |
| `201 Created` | A new record was created. The `Location` header points to it. |
| `204 No Content` | Delete succeeded. |
| `401 Unauthorized` | Missing or expired token, or wrong username/password on login. |
| `404 Not Found` | The id or username does not exist. The body has a message, for example `{"message": "Category not found."}`. |
| `500` | Unexpected server or database error. |
