/* =========================================================================
   Pizza Place Sales Analytics - analysis queries (Microsoft SQL Server)
   -------------------------------------------------------------------------
   These are the queries behind the three dashboard pages, plus the daily
   series the forecast notebook starts from. Each block is standalone: select
   it and run it in SSMS.
   ========================================================================= */

/* Helper view: one row per pizza sold, with the order date/time and the menu
   price attached, so every query below reads a single flat table. */
IF OBJECT_ID('dbo.sales_lines', 'V') IS NOT NULL DROP VIEW dbo.sales_lines;
GO
CREATE VIEW dbo.sales_lines AS
SELECT  od.order_details_id,
        od.order_id,
        o.[date]            AS order_date,
        o.[time]            AS order_time,
        od.pizza_id,
        p.pizza_type_id,
        pt.name             AS pizza_name,
        pt.category,
        p.size,
        od.quantity,
        p.price,
        od.quantity * p.price AS revenue
FROM    dbo.order_details od
JOIN    dbo.orders       o  ON o.order_id      = od.order_id
JOIN    dbo.pizzas       p  ON p.pizza_id      = od.pizza_id
JOIN    dbo.pizza_types  pt ON pt.pizza_type_id = p.pizza_type_id;
GO


/* 1. Headline numbers: total revenue, orders, pizzas sold and average order
      value - the four KPI cards on page 1. */
SELECT  ROUND(SUM(revenue), 2)                    AS total_revenue,
        COUNT(DISTINCT order_id)                  AS total_orders,
        SUM(quantity)                             AS pizzas_sold,
        ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM    dbo.sales_lines;


/* 2. Which pizzas earn the most money? Top 10 by revenue (page 1 chart). */
SELECT  TOP 10
        pizza_name,
        SUM(quantity)            AS pizzas_sold,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    dbo.sales_lines
GROUP BY pizza_name
ORDER BY revenue DESC;


/* 3. Which pizzas sell the most units? Top 10 by quantity (page 1 chart).
      This is a different ranking from revenue: cheap pizzas can win here. */
SELECT  TOP 10
        pizza_name,
        SUM(quantity)            AS pizzas_sold,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    dbo.sales_lines
GROUP BY pizza_name
ORDER BY pizzas_sold DESC;


/* 4. How is revenue split across the four menu categories? (page 1 donut) */
SELECT  category,
        SUM(quantity)                                    AS pizzas_sold,
        ROUND(SUM(revenue), 2)                           AS revenue,
        ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM    dbo.sales_lines
GROUP BY category
ORDER BY revenue DESC;


/* 5. How is revenue split across pizza sizes? (page 3 bar chart) */
SELECT  size,
        SUM(quantity)                                    AS pizzas_sold,
        ROUND(SUM(revenue), 2)                           AS revenue,
        ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM    dbo.sales_lines
GROUP BY size
ORDER BY revenue DESC;


/* 6. How does revenue move through the year? (page 1 revenue trend) */
SELECT  MONTH(order_date)        AS month_number,
        DATENAME(MONTH, MIN(order_date)) AS month_name,
        COUNT(DISTINCT order_id) AS orders,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    dbo.sales_lines
GROUP BY MONTH(order_date)
ORDER BY month_number;


/* 7. Which weekday is the busiest? Orders and pizzas sold per weekday
      (page 2 bar chart). Monday = 1 through Sunday = 7. */
SELECT  (DATEPART(WEEKDAY, order_date) + @@DATEFIRST - 2) % 7 + 1 AS weekday_number,
        DATENAME(WEEKDAY, order_date)                              AS weekday_name,
        COUNT(DISTINCT order_id) AS orders,
        SUM(quantity)            AS pizzas_sold,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    dbo.sales_lines
GROUP BY (DATEPART(WEEKDAY, order_date) + @@DATEFIRST - 2) % 7 + 1,
         DATENAME(WEEKDAY, order_date)
ORDER BY weekday_number;


/* 8. What time of day does the shop actually sell? Pizzas sold and revenue
      by hour of the order (page 2 line chart). */
SELECT  DATEPART(HOUR, order_time) AS hour_of_day,
        COUNT(DISTINCT order_id)   AS orders,
        SUM(quantity)              AS pizzas_sold,
        ROUND(SUM(revenue), 2)     AS revenue
FROM    dbo.sales_lines
GROUP BY DATEPART(HOUR, order_time)
ORDER BY hour_of_day;


/* 9. Which pizzas are the weakest sellers? Bottom 10 by revenue, to decide
      what leaves the menu. */
SELECT  TOP 10
        pizza_name,
        category,
        SUM(quantity)            AS pizzas_sold,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    dbo.sales_lines
GROUP BY pizza_name, category
ORDER BY revenue ASC;


/* 10. The daily series the forecast notebook starts from: one row per calendar
       day with revenue, orders and pizzas sold. This is the table that becomes
       notebook/forecast.ipynb (lags are built on top of it in Python). */
SELECT  order_date,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity)            AS total_pizzas_sold,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    dbo.sales_lines
GROUP BY order_date
ORDER BY order_date;
