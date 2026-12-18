<div align="center">

# POS Cashier API

**A REST API for a point-of-sale system: products, customers, employees, sales and invoices, behind JWT login.**

<img src="https://img.shields.io/badge/.NET_9-FCE4EC?style=flat-square&logo=dotnet&logoColor=B4235C" alt=".NET 9" />
<img src="https://img.shields.io/badge/ASP.NET_Core_Minimal_API-EFE7FB?style=flat-square&logo=dotnet&logoColor=6B4BA1" alt="ASP.NET Core Minimal API" />
<img src="https://img.shields.io/badge/EF_Core_9-FFEDE6?style=flat-square&logo=dotnet&logoColor=B4532A" alt="EF Core 9" />
<img src="https://img.shields.io/badge/SQL_Server-FCE4EC?style=flat-square&logo=microsoftsqlserver&logoColor=B4235C" alt="SQL Server" />
<img src="https://img.shields.io/badge/JWT-EFE7FB?style=flat-square&logo=jsonwebtokens&logoColor=6B4BA1" alt="JWT" />
<img src="https://img.shields.io/badge/AutoMapper-FFEDE6?style=flat-square" alt="AutoMapper" />
<img src="https://img.shields.io/badge/Docker_Compose-FCE4EC?style=flat-square&logo=docker&logoColor=B4235C" alt="Docker Compose" />
<img src="https://img.shields.io/badge/Postman-43_requests_passing-EFE7FB?style=flat-square&logo=postman&logoColor=6B4BA1" alt="Postman: 43 requests" />

[Quick start](#quick-start) · [Raw JSON examples](#request-and-response-examples) · [API reference](docs/API.md) · [Postman collection](docs/postman/POS-API.postman_collection.json) · [Test report](#testing)

<br/>

<img src="docs/assets/demo.svg" alt="Demo: start the stack with Docker, log in, create a product and read an invoice" width="100%" />

</div>

## About

A small shop needs one place to record what it sells and who bought it. This API is the backend for a cashier app: the cashier logs in, picks products from the catalogue, records the sale for a customer, and the API returns a full invoice with every line item, product and category.

It was built as my final exam (UAS) project for an API programming course at Universitas Kristen Duta Wacana, and I wrote it on my own: data model, migrations, endpoints, authentication and testing.

## Features

- **39 endpoints over 7 resources.** Full CRUD for categories, products, customers, employees, sales, sale items and users.
- **Invoice in one call.** `GET /api/v1/sale/invoice/{id}` returns the sale with its customer, line items, products and categories, loaded with EF Core `Include` / `ThenInclude`.
- **JWT authentication.** Register and log in to get a token valid for 1 hour. Every other endpoint is protected with `RequireAuthorization()`.
- **Hashed passwords.** Passwords are hashed with SHA-256 before they are stored, and the JWT signing key comes from configuration, not from the code.
- **DTOs and AutoMapper.** Entities never leave the API directly. Request and response shapes are separate DTOs mapped with AutoMapper profiles.
- **Repository pattern.** Each resource has an interface (`ICategory`, `ISale`, ...) and an EF Core implementation, registered through dependency injection.
- **Code-first database.** The schema comes from EF Core migrations, with foreign keys and cascade deletes between categories, products, customers, sales and sale items.

## Tech stack

| Layer | Technology |
| --- | --- |
| Runtime | .NET 9, ASP.NET Core Minimal API |
| Data | Entity Framework Core 9, SQL Server (Express locally, 2022 in Docker) |
| Auth | JWT Bearer (`Microsoft.AspNetCore.Authentication.JwtBearer`), SHA-256 password hashing |
| Mapping | AutoMapper 12 |
| API spec | Built-in OpenAPI document (`/openapi/v1.json`) |
| Testing | Postman and Insomnia during development, Newman for the automated run |
| Demo | Docker Compose (SQL Server + schema init + API) |

## Architecture

```mermaid
flowchart LR
    Client["Cashier app / Postman"] -->|"HTTP + JWT"| API["Minimal API endpoints<br/>Program.cs"]
    API --> Auth["JWT Bearer<br/>TokenHelper, HashHelper"]
    API --> Map["AutoMapper<br/>DTO/"]
    API --> Repo["Repositories<br/>Data/I*.cs + *EF.cs"]
    Repo --> Ctx["ApplicationDbContext<br/>EF Core"]
    Ctx --> DB[("SQL Server<br/>UAS_Clara0607")]
```

### Database

```mermaid
erDiagram
    Categories ||--o{ Products : contains
    Customers ||--o{ Sales : makes
    Sales ||--o{ SaleItems : has
    Products ||--o{ SaleItems : "sold as"
    Categories {
        int CategoryID PK
        string CategoryName
    }
    Products {
        int ProductID PK
        string ProductName
        decimal Price
        int Stock
        int CategoryID FK
        string Description
    }
    Customers {
        int CustomerID PK
        string Name
        string PhoneNumber
        string Email
        string Address
    }
    Sales {
        int SaleID PK
        datetime SaleDate
        decimal TotalAmount
        int CustomerId FK
    }
    SaleItems {
        int SaleItemID PK
        int SaleID FK
        int ProductID FK
        int Quantity
        decimal Price
    }
    Employees {
        int EmployeeID PK
        string Name
        string PhoneNumber
        string Email
        string Position
    }
    AspUsers {
        string Username PK
        string Password
        string Email
    }
```

The full SQL schema is in [`docs/database/schema.sql`](docs/database/schema.sql), generated from the EF Core migration.

### Project structure

```text
.
├── Program.cs              # service setup, JWT config and all endpoints
├── Models/                 # EF Core entities
├── DTO/                    # request/response DTOs and the AutoMapper profile
├── Data/                   # repository interfaces, EF implementations, DbContext
├── Helpers/                # JWT token and password hashing helpers
├── Migrations/             # EF Core migration (UAS_CLARA)
├── docs/
│   ├── API.md              # endpoint reference with real request/response examples
│   ├── openapi.json        # OpenAPI 3 document exported from the running API
│   ├── postman/            # Postman collection (also runs with Newman)
│   ├── testing/            # HTML report of the latest Newman run
│   └── database/           # SQL schema
├── Dockerfile
└── docker-compose.yml      # SQL Server + schema init + API
```

## Quick start

### Option 1: Docker (no .NET or SQL Server needed)

```bash
git clone https://github.com/claraanjelitakd/pos-cashier-api-dotnet.git
cd pos-cashier-api-dotnet
cp .env.example .env          # then change SA_PASSWORD and JWT_KEY
docker compose up --build
```

The API runs on `http://localhost:5235`. Compose starts SQL Server 2022, creates the database from `docs/database/schema.sql`, then starts the API.

### Option 2: Run locally

Requirements: [.NET 9 SDK](https://dotnet.microsoft.com/download), SQL Server or SQL Server Express, and the EF Core CLI (`dotnet tool install -g dotnet-ef`).

```bash
git clone https://github.com/claraanjelitakd/pos-cashier-api-dotnet.git
cd pos-cashier-api-dotnet

# appsettings.json points to .\SQLEXPRESS with Windows authentication.
# To use another server, override it (and the JWT secret) with environment variables
# (PowerShell: $env:ConnectionStrings__DefaultConnection = "...")
export ConnectionStrings__DefaultConnection="Server=localhost,1433;Database=UAS_Clara0607;User Id=sa;Password=<your password>;TrustServerCertificate=True;"
export Jwt__Key="<a random secret of at least 32 characters>"

dotnet ef database update     # creates the tables from the migration
dotnet run                    # http://localhost:5235
```

| Setting | Where | Example |
| --- | --- | --- |
| `ConnectionStrings:DefaultConnection` | `appsettings.json` or env `ConnectionStrings__DefaultConnection` | `Server=localhost,1433;Database=UAS_Clara0607;User Id=sa;Password=...;TrustServerCertificate=True;` |
| `Jwt:Key` | `appsettings.json` or env `Jwt__Key` | at least 32 random characters |

### Try it

```bash
# 1. register and log in
curl localhost:5235/api/v1/register -H "Content-Type: application/json" \
  -d '{"username":"kasir01","password":"Kasir#2025","email":"kasir01@example.com"}'
TOKEN=$(curl -s localhost:5235/api/v1/login -H "Content-Type: application/json" \
  -d '{"username":"kasir01","password":"Kasir#2025"}' | sed -E 's/.*"token":"([^"]+)".*/\1/')

# 2. call a protected endpoint
curl localhost:5235/api/v1/category -H "Authorization: Bearer $TOKEN"
```

Or import [`docs/postman/POS-API.postman_collection.json`](docs/postman/POS-API.postman_collection.json) into Postman and run the whole collection. The login request saves the token for you.

## API overview

All routes are under `/api/v1`. Full details, request bodies and real responses are in [docs/API.md](docs/API.md).

| Resource | Endpoints |
| --- | --- |
| Auth | `POST /register` · `POST /login` · `GET /cekpass/{password}` |
| Users | `GET /user` · `GET /user/{username}` · `PUT /user` · `DELETE /user/{username}` |
| Categories | `GET /category` · `GET /category/{id}` · `POST /category` · `PUT /category` · `DELETE /category/{id}` |
| Products | `GET /product` · `GET /product/{id}` · `POST /product` · `PUT /product` · `DELETE /product/{id}` |
| Customers | `GET /customer` · `GET /customer/{id}` · `POST /customer` · `PUT /customer` · `DELETE /customer/{id}` |
| Employees | `GET /employee` · `GET /employee/{id}` · `POST /employee` · `PUT /employee` · `DELETE /employee/{id}` |
| Sales | `GET /sale` · `GET /sale/{id}` · `POST /sale` · `PUT /sale` · `DELETE /sale/{id}` · `GET /sale/all` · `GET /sale/invoice/{id}` |
| Sale items | `GET /saleitem` · `GET /saleitem/{id}` · `POST /saleitem` · `PUT /saleitem` · `DELETE /saleitem/{id}` |


## Request and response examples

Raw HTTP requests and responses captured from a real run against SQL Server 2022 (only the JWT is shortened). Every endpoint with its full example is in [docs/API.md](docs/API.md).

### Log in

```http
POST /api/v1/login HTTP/1.1
Host: localhost:5235
Content-Type: application/json

{
  "username": "kasir01",
  "password": "Kasir#2025"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Imt..."
}
```

### Create a product

```http
POST /api/v1/product HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "productName": "Teh Botol 350ml",
  "price": 5000,
  "stock": 120,
  "categoryID": 1,
  "description": "Teh melati dalam botol"
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/product/1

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

### Get an invoice

One call returns the sale, the customer and every line item with its product and category.

```http
GET /api/v1/sale/invoice/1 HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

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

### Errors

**No token**

```http
GET /api/v1/category HTTP/1.1
Host: localhost:5235
```

```http
HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer
```

**Wrong password**

```http
POST /api/v1/login HTTP/1.1
Host: localhost:5235
Content-Type: application/json

{
  "username": "kasir01",
  "password": "salah"
}
```

```http
HTTP/1.1 401 Unauthorized
```

**Missing id**

```http
GET /api/v1/category/99 HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 404 Not Found
Content-Type: application/json; charset=utf-8

{
  "message": "Category not found."
}
```

### More examples

<details>
<summary><b>Auth and users</b></summary>

**Register**

```http
POST /api/v1/register HTTP/1.1
Host: localhost:5235
Content-Type: application/json

{
  "username": "kasir01",
  "password": "Kasir#2025",
  "email": "kasir01@example.com"
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/register/kasir01

{
  "username": "kasir01",
  "password": "ZeoXjB78sq1osyNePNI0KsyCtdOX+RyOtysEQmJRg2U=",
  "email": "kasir01@example.com"
}
```

**Get a user**

```http
GET /api/v1/user/kasir01 HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "username": "kasir01",
  "password": "ZeoXjB78sq1osyNePNI0KsyCtdOX+RyOtysEQmJRg2U=",
  "email": "kasir01@example.com"
}
```

**Change email and password**

```http
PUT /api/v1/user HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "username": "kasir01",
  "password": "Kasir#2026",
  "email": "kasir01@example.com"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "username": "kasir01",
  "password": "CzvDM/2l1JvOTXcatueqDr/VZJVJ99bzrQL+bYasIko=",
  "email": "kasir01@example.com"
}
```

</details>

<details>
<summary><b>Categories</b></summary>

**Create**

```http
POST /api/v1/category HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "categoryName": "Minuman"
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/category/1

{
  "categoryID": 1,
  "categoryName": "Minuman"
}
```

**List**

```http
GET /api/v1/category HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

[
  {
    "categoryID": 1,
    "categoryName": "Minuman"
  },
  {
    "categoryID": 2,
    "categoryName": "Makanan Ringan"
  }
]
```

**Rename**

```http
PUT /api/v1/category HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "categoryID": 2,
  "categoryName": "Snack"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "categoryID": 2,
  "categoryName": "Snack"
}
```

**Delete**

```http
DELETE /api/v1/category/3 HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 204 No Content
```

</details>

<details>
<summary><b>Products</b></summary>

**Get one (with category)**

```http
GET /api/v1/product/1 HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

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

**Update**

```http
PUT /api/v1/product HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "productID": 1,
  "productName": "Teh Botol 350ml",
  "price": 5500,
  "stock": 110,
  "categoryID": 1,
  "description": "Teh melati dalam botol"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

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

</details>

<details>
<summary><b>Customers</b></summary>

**Create**

```http
POST /api/v1/customer HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "name": "Budi Santoso",
  "phoneNumber": "081234567890",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/customer/1

{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567890",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

**Update**

```http
PUT /api/v1/customer HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567899",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "customerID": 1,
  "name": "Budi Santoso",
  "phoneNumber": "081234567899",
  "email": "budi@example.com",
  "address": "Jl. Kaliurang Km 5, Yogyakarta"
}
```

</details>

<details>
<summary><b>Employees</b></summary>

**Create**

```http
POST /api/v1/employee HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Kasir"
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/employee/Sari Wulandari

{
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Kasir"
}
```

**Update**

```http
PUT /api/v1/employee HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "employeeID": 1,
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Supervisor"
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "name": "Sari Wulandari",
  "phoneNumber": "082233445566",
  "email": "sari@example.com",
  "position": "Supervisor"
}
```

</details>

<details>
<summary><b>Sales and sale items</b></summary>

**Create a sale**

```http
POST /api/v1/sale HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 36000,
  "customerId": 1
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/sale/1

{
  "saleID": 1,
  "saleDate": "2025-06-13T10:30:00",
  "totalAmount": 36000,
  "customerId": 1
}
```

**Add a line item**

```http
POST /api/v1/saleitem HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "saleID": 1,
  "productID": 1,
  "quantity": 2,
  "price": 5500
}
```

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/v1/saleitem/1

{
  "saleItemID": 1,
  "sale": null,
  "product": null,
  "price": 5500,
  "quantity": 2
}
```

**Change a line item**

```http
PUT /api/v1/saleitem HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "saleItemID": 1,
  "saleID": 1,
  "productID": 1,
  "quantity": 3,
  "price": 5500
}
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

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

**Get a sale with its customer**

```http
GET /api/v1/sale/1 HTTP/1.1
Host: localhost:5235
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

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

</details>

## Testing

During development the endpoints were tested by hand in **Postman** and **Insomnia**. For this documentation the same flow was turned into a Postman collection and run with Newman against a fresh SQL Server database:

| | Executed | Failed |
| --- | --- | --- |
| Requests | 43 | 0 |
| Assertions | 45 | 0 |

The collection covers all 39 endpoints plus negative cases (wrong password, missing token, missing id). It runs in order (register, login, create, read, update, invoice, then cleanup), saves the token and new ids in variables, and deletes its own data at the end, so it can be run again on the same database. The HTML report is in [`docs/testing/postman-report.html`](docs/testing/postman-report.html) (download it and open it in a browser).

```bash
docker compose up -d --build
npx newman run docs/postman/POS-API.postman_collection.json
```

## Changelog

**December 2026 (documentation pass)**

- Implemented `ProductEF.GetProductById`, so `GET`, `PUT` and `DELETE /product/{id}` work.
- `PUT /saleitem` now returns the updated sale item instead of failing on a wrong DTO mapping.
- A missing id now answers `404` with a message instead of `500`.
- The JWT signing key is no longer committed: it is read from `Jwt__Key` (or `appsettings.Development.json` for local development), and the app refuses to start without one.

## Next steps

- Switch password hashing to a salted algorithm (BCrypt or ASP.NET Core Identity's hasher) and stop returning password hashes from `GET /user`.
- Add Swagger UI or Scalar for interactive docs.
- Add unit tests for the repositories.

## Author

**Clara Angelita Karunia Dewi** · [GitHub](https://github.com/claraanjelitakd) · [LinkedIn](https://id.linkedin.com/in/clara-angelita-karunia-dewi-77b5b228b)

## License

[MIT](LICENSE)
