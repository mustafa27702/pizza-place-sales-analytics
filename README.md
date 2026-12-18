# Pizza Place Sales Analytics

One year of sales from a pizza restaurant, taken apart to answer four questions a shop manager actually asks: how much did we sell, when do we sell it, which pizzas earn the money, and where can the next dollar come from.

**This is a public dataset, not company data.** The project was built as the final deliverable of a three-month data analysis training internship at Corelia Meapal (November 2025 to January 2026).

## Dashboard

Three pages from the Power BI report I built. Open any image at full size, or read [the three pages as a single PDF](dashboard/pizza-place-sales-dashboard.pdf).

### 1. Sales overview

![Sales overview: total revenue, orders, pizzas sold, average order value, top pizzas by revenue and by quantity, revenue by category, revenue trend and orders by month](dashboard/1-sales-overview.png)

### 2. Time analysis

![Time analysis: orders by hour of day and by weekday, with day and category slicers](dashboard/2-time-analysis.png)

### 3. Product performance

![Product performance: revenue by pizza size and a table of pizzas with category, size, units sold and revenue](dashboard/3-product-performance.png)

## Why this analysis matters

A pizza shop has fixed ovens, fixed shifts and a menu that is expensive to keep broad. The questions that decide its week are ordinary ones: which hours and days need more people, which pizzas earn their place on the menu, and roughly how much will we sell. This project answers them from the transaction log rather than from opinion.

## Data

- **Dataset:** [Pizza Place Sales](https://mavenanalytics.io/data-playground/pizza-place-sales), published by Maven Analytics in its data playground (public domain, sourced from Vincent Arel-Bundock's Rdatasets). Downloaded as CSV from Kaggle: [Pizza Place Sales on Kaggle](https://www.kaggle.com/datasets/mysarahmadbhat/pizza-place-sales).
- **Period:** 1 January 2015 to 31 December 2015, a fictitious pizza place.
- **Shape:** 21,350 orders, 48,620 pizza lines, 49,574 pizzas sold, $817,860.05 of revenue.
- **Four relational tables:**
  - `orders`: order_id, date, time
  - `order_details`: order_details_id, order_id, pizza_id, quantity
  - `pizzas`: pizza_id, pizza_type_id, size, price
  - `pizza_types`: pizza_type_id, name, category, ingredients

## Tools

- **SQL Server (SSMS)** for loading the tables and building the relational model.
- **Python** (Pandas, NumPy) in Jupyter for cleaning, joining and feature work.
- **scikit-learn** for the Linear Regression forecast.
- **Power BI** for the dashboard and its KPI measures.

## Method

### 1. Modelling the tables in SQL Server

The four CSV files went into SQL Server through SSMS and the relationships the flat files only imply were rebuilt: primary keys on `orders.order_id`, `order_details.order_details_id`, `pizzas.pizza_id` and `pizza_types.pizza_type_id`, with foreign keys from `order_details` to `orders` and to `pizzas`, and from `pizzas` to `pizza_types`. With the keys in place, revenue can be sliced by category or size without double counting the lines.

The scripts are in [`sql/`](sql): [`01_schema.sql`](sql/01_schema.sql) creates the tables, keys, checks and indexes, and [`02_analysis.sql`](sql/02_analysis.sql) holds the ten queries behind the dashboard, each with one line saying what it answers. The queries are written for SQL Server, and a SQLite port in [`sql/sqlite/`](sql/sqlite) is what actually ran here: `python scripts/build_sqlite_db.py` loads the four cleaned files into a database and `python scripts/run_sql_check.py` runs every query. [sql/RESULTS.md](sql/RESULTS.md) is that output, so the numbers below can be traced back to a query.

### 2. Cleaning and transforming in Python

- The raw files came in Windows-1252 encoding and were re-encoded to UTF-8 before they would load cleanly in Jupyter.
- Looked at the raw files in Excel first to get the shape of the data and spot the obvious problems before writing any code.
- Cleaned in Pandas in [`original/PizzaStore.ipynb`](original/PizzaStore.ipynb): dropped nulls and duplicates, removed non-positive quantities and prices, standardised size and category text, then checked referential integrity so every line points at a real order and a real pizza.
- Joined the four tables into one line-level table and computed line revenue as quantity times price, then rolled it up to one row per day.

The cleaned output is the four files in [`data/`](data).

### 3. Forecasting daily revenue

The forecast is in [`notebook/forecast.ipynb`](notebook/forecast.ipynb). It predicts one day of revenue from information available before that day starts: yesterday's revenue, the average of the previous 7 days, the average of the previous 28 days, the weekday, the month, and a holiday-period flag. Every input is shifted back at least one day, so the model never sees the day it is predicting.

Trained on the first 80% of days in date order (29 January to 24 October 2015) and scored on the last 20% (25 October to 31 December 2015, 68 days):

| Model | RMSE | MAE | R2 |
|---|---|---|---|
| Linear regression, past days only | $619 | $396 | 0.10 |
| Naive: yesterday's revenue | $764 | $529 | -0.38 |
| Naive: average of the last 7 days | $664 | $432 | -0.04 |
| Flat line at the average day | $656 | $414 | -0.01 |

Read plainly: the model beats both naive rules and beats a flat line, and it explains about 10% of the day-to-day variation. That is the honest result. Daily revenue in this dataset is mostly noise, the average day is $2,241, and the typical gap from one day to the next is $510. One year of data and past sales alone do not support a much better number, and a higher one would be a sign of leakage rather than skill.

Two caveats, both shown in the notebook rather than left out:

- **Month as a category scores worse** (R2 -0.28) because November and December appear only in the test set, so a category encoding spends coefficients on months it can never test. Month as a number is what the headline model uses.
- **Dropping the seven days the shop never opened** lifts R2 to 0.24. Those are days no forecast could have called, so the headline number keeps them in.

The original notebook is kept unchanged in [`original/PizzaStore.ipynb`](original/PizzaStore.ipynb). It predicted daily revenue from `total_orders` and `total_pizzas_sold` for the same day, plus weekday and month, and scored R2 = 0.99 on a random split. Those inputs are what revenue is made of: in that same notebook, same-day revenue correlates with same-day pizzas sold at 0.99. The model was explaining revenue from revenue, so the 0.99 measures arithmetic, not forecasting. The rebuild replaces the inputs and the split, which is why the number is smaller and worth something.

### 4. Dashboard

A three-page Power BI report on top of the modelled data: a sales overview (revenue, orders, average order value, top pizzas by revenue and by quantity, category mix, monthly trend), a time page (orders by hour and by weekday, with day and category slicers), and a product page (revenue by size plus a filterable table of every pizza with its category, size, units and revenue).

## Key findings

- **$817.86K of revenue** across **21,350 orders** and **49,574 pizzas**, at an **average order value of $38.31**. Monthly revenue stayed inside a $64K to $73K band all year, so the average order value carries the total rather than growth.
- **The Thai Chicken Pizza is the top earner at $43.4K**, with the Barbecue Chicken at $42.8K and the California Chicken at $41.4K. The specialty chicken pizzas make more money per unit than the pizzas that sell the most.
- **The Classic Deluxe Pizza is the volume leader** at 2,453 pizzas, ahead of the Barbecue Chicken (2,432), Hawaiian (2,422), Pepperoni (2,418) and Thai Chicken (2,371).
- **Classic is the biggest category at 26.9% of revenue**, with Supreme at 25.5%, Chicken at 24.0% and Veggie at 23.7%. No category dominates, so the menu is balanced rather than dependent on one line.
- **Friday is the busiest day: 3,538 orders and 8,242 pizzas.** Sunday is the quietest at 2,624 orders, about a quarter fewer than Friday.
- **Lunch drives the day.** 12:00 is the busiest hour by a wide margin (6,776 pizzas, $111.9K), then demand falls through the afternoon, with 14:00 and 15:00 the quiet stretch before the dinner rise at 17:00 to 18:00. Before 11:00 the shop barely sells anything.
- **Large is the money size: $375.3K, 45.9% of revenue.** Medium follows at $249.4K (30.5%) and Small at $178.1K (21.8%).
- **XL and XXL barely exist:** $14.1K and $1.0K, 1.8% of revenue between them, while still taking up packaging and oven space.
- **The Brie Carre Pizza is the weakest seller at $11.6K** from 490 pizzas, less than a third of the Thai Chicken's revenue.
- **Seven dates have no orders at all:** 24 and 25 September, 5, 12, 19 and 26 October, and 25 December. The shop looks closed those days, which matters for the forecast.

## Recommendations

1. **Staff to the real curve.** Add hands for the Friday evening peak and the 12:00 lunch rush, and run a leaner floor between 14:00 and 15:00.
2. **Simplify the size menu.** Drop XL and XXL. They bring in under 2% of revenue and still cost packaging, prep time and oven space.
3. **Build the menu around Large.** At 45.9% of revenue it is the format customers have already chosen. Pricing, combos and packaging decisions should start there.
4. **Market the specialty chicken pizzas.** They earn more per unit than the volume leaders, and Thai Chicken is the single biggest revenue item.
5. **Retire the weakest sellers**, such as Brie Carre, and put that menu space behind the top five revenue pizzas.
6. **Use the afternoon lull.** A mid-day deal in the 14:00 to 15:00 window raises oven use without discounting the lunch and dinner peaks.

## What I would do next

- **Give the forecast a better input.** Same weekday last week (`lag_7`) is the obvious missing feature, and a calendar of planned closures would remove the worst errors the model makes.
- **Predict orders first, then revenue per order.** Orders are the thing that moves; revenue per order barely does, so splitting the target usually helps more than a better algorithm.
- **Add basket analysis.** Which pizzas get ordered together would let the shop design combos instead of guessing them.
- **Bring in cost, not just revenue.** The ingredient lists are in `pizza_types`, so margin per pizza is one join away, and margin is what decides whether a pizza stays on the menu.

## Repository structure

```
pizza-place-sales-analytics/
├── README.md
├── dashboard/
│   ├── 1-sales-overview.png
│   ├── 2-time-analysis.png
│   ├── 3-product-performance.png
│   └── pizza-place-sales-dashboard.pdf
├── notebook/
│   └── forecast.ipynb
├── original/
│   └── PizzaStore.ipynb
├── sql/
│   ├── 01_schema.sql
│   ├── 02_analysis.sql
│   ├── RESULTS.md
│   └── sqlite/
│       ├── 01_schema.sqlite.sql
│       └── 02_analysis.sqlite.sql
├── data/
│   ├── orders_cleaned.xlsx
│   ├── order_details_cleaned.xlsx
│   ├── pizzas_cleaned.xlsx
│   └── pizza_types_cleaned.xlsx
├── presentation/
│   └── sales-analytics-deck.pptx
├── pbix/
│   └── pizzastore.pbix
├── scripts/
│   ├── build_sqlite_db.py
│   └── run_sql_check.py
└── requirements.txt
```

## Running it

The notebook needs Python with pandas, scikit-learn, matplotlib and openpyxl:

```bash
pip install -r requirements.txt
jupyter notebook notebook/forecast.ipynb
```

The SQL needs nothing but Python, because it runs on a SQLite copy of the same tables:

```bash
python scripts/build_sqlite_db.py
python scripts/run_sql_check.py
```

For SQL Server, run `sql/01_schema.sql` in SSMS, import the four files from `data/`, then run `sql/02_analysis.sql`.

## About

I'm Mustafa Mohammed Abdelaziz, a data analyst based in Cairo, Egypt. I work in SQL, Python and Power BI, and I care most about the step after the chart: what the number changes. This project came out of a three-month training internship at Corelia Meapal (November 2025 to January 2026), and the data is a public Kaggle dataset, not company data.
