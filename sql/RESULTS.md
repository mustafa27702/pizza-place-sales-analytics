# What the SQL returns

This file is the output of `scripts/run_sql_check.py`, which runs `sql/sqlite/02_analysis.sqlite.sql` against a SQLite copy of the data built by `scripts/build_sqlite_db.py`. It is here so the numbers in the README and the dashboard can be checked against the queries without installing SQL Server.

## 1. Headline numbers: total revenue, orders, pizzas sold, average order value.

| total_revenue | total_orders | pizzas_sold | avg_order_value |
|---|---|---|---|
| 817,860.05 | 21350 | 49574 | 38.31 |

## 2. Which pizzas earn the most money? Top 10 by revenue.

| pizza_name | pizzas_sold | revenue |
|---|---|---|
| The Thai Chicken Pizza | 2371 | 43,434.25 |
| The Barbecue Chicken Pizza | 2432 | 42,768.00 |
| The California Chicken Pizza | 2370 | 41,409.50 |
| The Classic Deluxe Pizza | 2453 | 38,180.50 |
| The Spicy Italian Pizza | 1924 | 34,831.25 |
| The Southwest Chicken Pizza | 1917 | 34,705.75 |
| The Italian Supreme Pizza | 1884 | 33,476.75 |
| The Hawaiian Pizza | 2422 | 32,273.25 |
| The Four Cheese Pizza | 1902 | 32,265.70 |
| The Sicilian Pizza | 1938 | 30,940.50 |

## 3. Which pizzas sell the most units? Top 10 by quantity.

| pizza_name | pizzas_sold | revenue |
|---|---|---|
| The Classic Deluxe Pizza | 2453 | 38,180.50 |
| The Barbecue Chicken Pizza | 2432 | 42,768.00 |
| The Hawaiian Pizza | 2422 | 32,273.25 |
| The Pepperoni Pizza | 2418 | 30,161.75 |
| The Thai Chicken Pizza | 2371 | 43,434.25 |
| The California Chicken Pizza | 2370 | 41,409.50 |
| The Sicilian Pizza | 1938 | 30,940.50 |
| The Spicy Italian Pizza | 1924 | 34,831.25 |
| The Southwest Chicken Pizza | 1917 | 34,705.75 |
| The Big Meat Pizza | 1914 | 22,968.00 |

## 4. How is revenue split across the four menu categories?

| category | pizzas_sold | revenue | revenue_share_pct |
|---|---|---|---|
| Classic | 14888 | 220,053.10 | 26.91 |
| Supreme | 11987 | 208,197.00 | 25.46 |
| Chicken | 11050 | 195,919.50 | 23.96 |
| Veggie | 11649 | 193,690.45 | 23.68 |

## 5. How is revenue split across pizza sizes?

| size | pizzas_sold | revenue | revenue_share_pct |
|---|---|---|---|
| L | 18956 | 375,318.70 | 45.89 |
| M | 15635 | 249,382.25 | 30.49 |
| S | 14403 | 178,076.50 | 21.77 |
| XL | 552 | 14,076.00 | 1.72 |
| XXL | 28 | 1,006.60 | 0.12 |

## 6. How does revenue move through the year?

| month_number | month_name | orders | revenue |
|---|---|---|---|
| 1 | January | 1845 | 69,793.30 |
| 2 | February | 1685 | 65,159.60 |
| 3 | March | 1840 | 70,397.10 |
| 4 | April | 1799 | 68,736.80 |
| 5 | May | 1853 | 71,402.75 |
| 6 | June | 1773 | 68,230.20 |
| 7 | July | 1935 | 72,557.90 |
| 8 | August | 1841 | 68,278.25 |
| 9 | September | 1661 | 64,180.05 |
| 10 | October | 1646 | 64,027.60 |
| 11 | November | 1792 | 70,395.35 |
| 12 | December | 1680 | 64,701.15 |

## 7. Which weekday is the busiest? Monday = 1 through Sunday = 7.

| weekday_number | weekday_name | orders | pizzas_sold | revenue |
|---|---|---|---|---|
| 1 | Monday | 2794 | 6485 | 107,329.55 |
| 2 | Tuesday | 2973 | 6895 | 114,133.80 |
| 3 | Wednesday | 3024 | 6946 | 114,408.40 |
| 4 | Thursday | 3239 | 7478 | 123,528.50 |
| 5 | Friday | 3538 | 8242 | 136,073.90 |
| 6 | Saturday | 3158 | 7493 | 123,182.40 |
| 7 | Sunday | 2624 | 6035 | 99,203.50 |

## 8. What time of day does the shop actually sell?

| hour_of_day | orders | pizzas_sold | revenue |
|---|---|---|---|
| 9 | 1 | 4 | 83.00 |
| 10 | 8 | 18 | 303.65 |
| 11 | 1231 | 2728 | 44,935.80 |
| 12 | 2520 | 6776 | 111,877.90 |
| 13 | 2455 | 6413 | 106,065.70 |
| 14 | 1472 | 3613 | 59,201.40 |
| 15 | 1468 | 3216 | 52,992.30 |
| 16 | 1920 | 4239 | 70,055.40 |
| 17 | 2336 | 5211 | 86,237.45 |
| 18 | 2399 | 5417 | 89,296.85 |
| 19 | 2009 | 4406 | 72,628.90 |
| 20 | 1642 | 3534 | 58,215.40 |
| 21 | 1198 | 2545 | 42,029.80 |
| 22 | 663 | 1386 | 22,815.15 |
| 23 | 28 | 68 | 1,121.35 |

## 9. Which pizzas are the weakest sellers? Bottom 10 by revenue.

| pizza_name | category | pizzas_sold | revenue |
|---|---|---|---|
| The Brie Carre Pizza | Supreme | 490 | 11,588.50 |
| The Green Garden Pizza | Veggie | 997 | 13,955.75 |
| The Spinach Supreme Pizza | Supreme | 950 | 15,277.75 |
| The Mediterranean Pizza | Veggie | 934 | 15,360.50 |
| The Spinach Pesto Pizza | Veggie | 970 | 15,596.00 |
| The Calabrese Pizza | Supreme | 937 | 15,934.25 |
| The Italian Vegetables Pizza | Veggie | 981 | 16,019.25 |
| The Soppressata Pizza | Supreme | 961 | 16,425.75 |
| The Chicken Pesto Pizza | Chicken | 973 | 16,701.75 |
| The Chicken Alfredo Pizza | Chicken | 987 | 16,900.25 |

## 10. The daily series the forecast notebook starts from.

| order_date | total_orders | total_pizzas_sold | revenue |
|---|---|---|---|
| 2015-01-01 | 69 | 162 | 2,713.85 |
| 2015-01-02 | 67 | 165 | 2,731.90 |
| 2015-01-03 | 66 | 158 | 2,662.40 |
| 2015-01-04 | 52 | 106 | 1,755.45 |
| 2015-01-05 | 54 | 125 | 2,065.95 |
| 2015-01-06 | 64 | 147 | 2,428.95 |
| 2015-01-07 | 58 | 138 | 2,202.20 |
| 2015-01-08 | 72 | 173 | 2,838.35 |
| 2015-01-09 | 62 | 127 | 2,127.35 |
| 2015-01-10 | 65 | 146 | 2,463.95 |
| 2015-01-11 | 52 | 116 | 1,872.30 |
| 2015-01-12 | 55 | 119 | 1,919.05 |
| 2015-01-13 | 48 | 120 | 2,049.60 |
| 2015-01-14 | 62 | 150 | 2,527.40 |
| 2015-01-15 | 62 | 123 | 1,984.80 |

_358 rows in total; the first 15 are shown._
