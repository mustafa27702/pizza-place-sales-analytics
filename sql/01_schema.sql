/* =========================================================================
   Pizza Place Sales Analytics - schema (Microsoft SQL Server / SSMS)
   -------------------------------------------------------------------------
   Rebuilds the four tables from the cleaned files in data/ as a proper
   relational model. Column names match the cleaned files exactly, so the
   .xlsx files can be imported straight in with the Import Flat File wizard
   and then constrained here.

   Run order: 01_schema.sql, then load the four files, then 02_analysis.sql.
   Table creation order matters because of the foreign keys:
   pizza_types -> pizzas -> orders -> order_details.
   ========================================================================= */

/* Drop in reverse dependency order so the script can be re-run safely. */
IF OBJECT_ID('dbo.order_details', 'U') IS NOT NULL DROP TABLE dbo.order_details;
IF OBJECT_ID('dbo.orders',        'U') IS NOT NULL DROP TABLE dbo.orders;
IF OBJECT_ID('dbo.pizzas',        'U') IS NOT NULL DROP TABLE dbo.pizzas;
IF OBJECT_ID('dbo.pizza_types',   'U') IS NOT NULL DROP TABLE dbo.pizza_types;
GO

/* The menu: 32 pizza types, one row per recipe. */
CREATE TABLE dbo.pizza_types (
    pizza_type_id   VARCHAR(50)  NOT NULL,
    name            VARCHAR(100) NOT NULL,
    category        VARCHAR(50)  NOT NULL,   -- Chicken, Classic, Supreme, Veggie
    ingredients     VARCHAR(500) NULL,
    CONSTRAINT pk_pizza_types PRIMARY KEY (pizza_type_id)
);
GO

/* One row per pizza that can actually be sold: a type in a size, with a price.
   96 rows = 32 types x sizes. price is the menu price of one pizza. */
CREATE TABLE dbo.pizzas (
    pizza_id        VARCHAR(50)  NOT NULL,
    pizza_type_id   VARCHAR(50)  NOT NULL,
    size            VARCHAR(10)  NOT NULL,   -- S, M, L, XL, XXL
    price           DECIMAL(6,2) NOT NULL,
    CONSTRAINT pk_pizzas PRIMARY KEY (pizza_id),
    CONSTRAINT fk_pizzas_pizza_types
        FOREIGN KEY (pizza_type_id) REFERENCES dbo.pizza_types (pizza_type_id),
    CONSTRAINT ck_pizzas_price CHECK (price > 0)
);
GO

/* One row per order: when it was placed. The order has no customer column in
   this dataset, so order_id is the whole identity of a basket. */
CREATE TABLE dbo.orders (
    order_id        INT      NOT NULL,
    [date]          DATE     NOT NULL,
    [time]          TIME(0)  NOT NULL,
    CONSTRAINT pk_orders PRIMARY KEY (order_id)
);
GO

/* One row per line on an order: which pizza and how many.
   This is the fact table - every revenue number comes from quantity * price. */
CREATE TABLE dbo.order_details (
    order_details_id INT         NOT NULL,
    order_id         INT         NOT NULL,
    pizza_id         VARCHAR(50) NOT NULL,
    quantity         INT         NOT NULL,
    CONSTRAINT pk_order_details PRIMARY KEY (order_details_id),
    CONSTRAINT fk_order_details_orders
        FOREIGN KEY (order_id) REFERENCES dbo.orders (order_id),
    CONSTRAINT fk_order_details_pizzas
        FOREIGN KEY (pizza_id) REFERENCES dbo.pizzas (pizza_id),
    CONSTRAINT ck_order_details_quantity CHECK (quantity > 0)
);
GO

/* Indexes for the two joins the analysis runs constantly. */
CREATE INDEX ix_order_details_order_id ON dbo.order_details (order_id);
CREATE INDEX ix_order_details_pizza_id ON dbo.order_details (pizza_id);
CREATE INDEX ix_orders_date             ON dbo.orders ([date]);
GO

/* Line revenue is quantity * price. It is computed in the queries rather than
   stored, so a price correction in dbo.pizzas flows through every report. */
