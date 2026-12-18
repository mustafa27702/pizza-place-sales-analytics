/* =========================================================================
   Pizza Place Sales Analytics - schema, SQLite version
   -------------------------------------------------------------------------
   Same four tables, keys and checks as sql/01_schema.sql, written for SQLite
   so the analysis queries can actually be executed against the data without a
   SQL Server instance. scripts/build_sqlite_db.py runs this file, loads the
   cleaned .xlsx files from data/, and then scripts/run_sql_check.py runs
   sql/sqlite/02_analysis.sqlite.sql against it.
   ========================================================================= */

DROP VIEW  IF EXISTS sales_lines;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS pizzas;
DROP TABLE IF EXISTS pizza_types;

CREATE TABLE pizza_types (
    pizza_type_id   TEXT NOT NULL PRIMARY KEY,
    name            TEXT NOT NULL,
    category        TEXT NOT NULL,
    ingredients     TEXT
);

CREATE TABLE pizzas (
    pizza_id        TEXT NOT NULL PRIMARY KEY,
    pizza_type_id   TEXT NOT NULL REFERENCES pizza_types (pizza_type_id),
    size            TEXT NOT NULL,
    price           REAL NOT NULL CHECK (price > 0)
);

CREATE TABLE orders (
    order_id        INTEGER NOT NULL PRIMARY KEY,
    "date"          TEXT NOT NULL,          -- ISO date, YYYY-MM-DD
    "time"          TEXT NOT NULL           -- HH:MM:SS
);

CREATE TABLE order_details (
    order_details_id INTEGER NOT NULL PRIMARY KEY,
    order_id         INTEGER NOT NULL REFERENCES orders (order_id),
    pizza_id         TEXT NOT NULL REFERENCES pizzas (pizza_id),
    quantity         INTEGER NOT NULL CHECK (quantity > 0)
);

CREATE INDEX ix_order_details_order_id ON order_details (order_id);
CREATE INDEX ix_order_details_pizza_id ON order_details (pizza_id);
CREATE INDEX ix_orders_date            ON orders ("date");

CREATE VIEW sales_lines AS
SELECT  od.order_details_id,
        od.order_id,
        o."date"              AS order_date,
        o."time"              AS order_time,
        od.pizza_id,
        p.pizza_type_id,
        pt.name               AS pizza_name,
        pt.category,
        p.size,
        od.quantity,
        p.price,
        od.quantity * p.price AS revenue
FROM    order_details od
JOIN    orders       o  ON o.order_id       = od.order_id
JOIN    pizzas       p  ON p.pizza_id       = od.pizza_id
JOIN    pizza_types  pt ON pt.pizza_type_id = p.pizza_type_id;
