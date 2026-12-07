# Restaurant Database

A relational database for a restaurant, built in Microsoft SQL Server (T-SQL) during a university databases course (Babeș-Bolyai University, 2026).

## Schema

13 tables: `Employees`, `Customers`, `Categories`, `MenuItems`, `RestaurantTables`, `Orders`, `OrderItems`, `Reservations`, `Payments`, `Suppliers`, `SupplierItems`, `Ingredients` and `MenuItemIngredients`.

The schema has both kinds of relationships:

- **One-to-many:** a category has many menu items; a customer has many orders
- **Many-to-many:** orders ↔ menu items (through `OrderItems`), suppliers ↔ menu items (through `SupplierItems`), menu items ↔ ingredients (through `MenuItemIngredients`)

## Scripts

Run them in order in SQL Server Management Studio.

| File | What it does |
|---|---|
| `01_schema_data_queries.sql` | Creates the database and tables, inserts sample data (including one insert that deliberately violates referential integrity), then runs UPDATE/DELETE statements and queries that use `UNION`/`INTERSECT`/`EXCEPT`, every join type, `IN`/`EXISTS` subqueries, `GROUP BY`/`HAVING` and `ANY`/`ALL` |
| `02_versioning.sql` | A schema versioning system: 7 stored procedures that each change the schema, 7 that undo those changes, a table mapping each version to its procedures, and a generic `GoToVersion` procedure that moves the database to any version |
| `03_test_framework.sql` | Creates the tables used to record performance tests (script provided by the course) |
| `04_performance_tests.sql` | Creates 3 views plus the `InsertRows` and `RunTest` procedures, then clears the test tables and times inserts and view queries on 100 and 10,000 rows |

## Example

```sql
EXEC GoToVersion 7;   -- apply every schema change
EXEC GoToVersion 0;   -- undo all of them
```
