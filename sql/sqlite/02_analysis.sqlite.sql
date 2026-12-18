/* =========================================================================
   Pizza Place Sales Analytics - analysis queries, SQLite version
   -------------------------------------------------------------------------
   The same ten questions as sql/02_analysis.sql, written for SQLite so they
   can be executed for real. Differences are dialect only:
     - MONTH()/DATENAME()   -> strftime('%m') and a CASE for the name
     - DATEPART(HOUR, time) -> substr(time, 1, 2)
     - DATEPART(WEEKDAY)    -> strftime('%w') (0 = Sunday .. 6 = Saturday)
     - TOP 10               -> ORDER BY ... LIMIT 10
   Each statement is separated by a blank line; scripts/run_sql_check.py
   splits on ';' and runs them in order.
   ========================================================================= */

/* 1. Headline numbers: total revenue, orders, pizzas sold, average order value. */
SELECT  ROUND(SUM(revenue), 2)                                        AS total_revenue,
        COUNT(DISTINCT order_id)                                      AS total_orders,
        SUM(quantity)                                                 AS pizzas_sold,
        ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2)             AS avg_order_value
FROM    sales_lines;

/* 2. Which pizzas earn the most money? Top 10 by revenue. */
SELECT  pizza_name,
        SUM(quantity)          AS pizzas_sold,
        ROUND(SUM(revenue), 2) AS revenue
FROM    sales_lines
GROUP BY pizza_name
ORDER BY revenue DESC
LIMIT 10;

/* 3. Which pizzas sell the most units? Top 10 by quantity. */
SELECT  pizza_name,
        SUM(quantity)          AS pizzas_sold,
        ROUND(SUM(revenue), 2) AS revenue
FROM    sales_lines
GROUP BY pizza_name
ORDER BY pizzas_sold DESC
LIMIT 10;

/* 4. How is revenue split across the four menu categories? */
SELECT  category,
        SUM(quantity)          AS pizzas_sold,
        ROUND(SUM(revenue), 2) AS revenue,
        ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM    sales_lines
GROUP BY category
ORDER BY revenue DESC;

/* 5. How is revenue split across pizza sizes? */
SELECT  size,
        SUM(quantity)          AS pizzas_sold,
        ROUND(SUM(revenue), 2) AS revenue,
        ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM    sales_lines
GROUP BY size
ORDER BY revenue DESC;

/* 6. How does revenue move through the year? */
SELECT  CAST(strftime('%m', order_date) AS INTEGER) AS month_number,
        CASE strftime('%m', order_date)
            WHEN '01' THEN 'January'   WHEN '02' THEN 'February'
            WHEN '03' THEN 'March'     WHEN '04' THEN 'April'
            WHEN '05' THEN 'May'       WHEN '06' THEN 'June'
            WHEN '07' THEN 'July'      WHEN '08' THEN 'August'
            WHEN '09' THEN 'September' WHEN '10' THEN 'October'
            WHEN '11' THEN 'November'  WHEN '12' THEN 'December'
        END                          AS month_name,
        COUNT(DISTINCT order_id)     AS orders,
        ROUND(SUM(revenue), 2)       AS revenue
FROM    sales_lines
GROUP BY month_number
ORDER BY month_number;

/* 7. Which weekday is the busiest? Monday = 1 through Sunday = 7. */
SELECT  ((CAST(strftime('%w', order_date) AS INTEGER) + 6) % 7) + 1 AS weekday_number,
        CASE strftime('%w', order_date)
            WHEN '1' THEN 'Monday'    WHEN '2' THEN 'Tuesday'
            WHEN '3' THEN 'Wednesday' WHEN '4' THEN 'Thursday'
            WHEN '5' THEN 'Friday'    WHEN '6' THEN 'Saturday'
            WHEN '0' THEN 'Sunday'
        END                          AS weekday_name,
        COUNT(DISTINCT order_id)     AS orders,
        SUM(quantity)                AS pizzas_sold,
        ROUND(SUM(revenue), 2)       AS revenue
FROM    sales_lines
GROUP BY weekday_number
ORDER BY weekday_number;

/* 8. What time of day does the shop actually sell? */
SELECT  CAST(substr(order_time, 1, 2) AS INTEGER) AS hour_of_day,
        COUNT(DISTINCT order_id)                  AS orders,
        SUM(quantity)                             AS pizzas_sold,
        ROUND(SUM(revenue), 2)                    AS revenue
FROM    sales_lines
GROUP BY hour_of_day
ORDER BY hour_of_day;

/* 9. Which pizzas are the weakest sellers? Bottom 10 by revenue. */
SELECT  pizza_name,
        category,
        SUM(quantity)          AS pizzas_sold,
        ROUND(SUM(revenue), 2) AS revenue
FROM    sales_lines
GROUP BY pizza_name, category
ORDER BY revenue ASC
LIMIT 10;

/* 10. The daily series the forecast notebook starts from. */
SELECT  order_date,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity)            AS total_pizzas_sold,
        ROUND(SUM(revenue), 2)   AS revenue
FROM    sales_lines
GROUP BY order_date
ORDER BY order_date;
