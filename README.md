# BikeSale Inventory Longevity Analysis

## Project Overview

This project estimates the inventory longevity of each product at each store in the `BikeSale` database. Inventory longevity represents the estimated number of days the current stock can cover, based on the product's observed daily sales velocity.

The analysis is provided in two SQL implementations:

- one version using Common Table Expressions (`CTE`)
- one version using temporary tables

Both scripts follow the same calculation logic and return the same output structure.

## Repository Structure

```text
.
├── BikeSale.sql
├── inventory_longevity_cte.sql
├── inventory_longevity_temp_tables.sql
└── README.md
```

## Data Source

The `BikeSale` database is created and populated by running `BikeSale.sql`.

The analysis uses the following tables:

- `sales.orders`
- `sales.order_items`
- `production.stocks`

The `sales.orders` and `sales.order_items` tables are joined through `order_id` to calculate sales for each product at each store. The `production.stocks` table provides the current inventory quantity for every store-product combination.

## Calculation Logic

The analysis is completed in four main steps:

1. **Calculate total sales**  
   The total quantity sold is calculated for each `store_id` and `product_id`.

2. **Calculate the sales period**  
   The sales period is calculated as the difference, in days, between the first and last recorded `order_date` for each product at each store. If both dates are the same, the period is treated as one day to prevent division by zero.

3. **Calculate daily sales velocity**  
   Daily sales velocity is calculated by dividing the total quantity sold by the sales period.

4. **Calculate inventory longevity**  
   The calculated sales velocity is joined to `production.stocks`. Current stock is divided by daily sales velocity, and the result is rounded down with `FLOOR`.

A `LEFT JOIN` is used in the final step so that all records from `production.stocks` remain in the output. If a product has inventory but no matching sales history, its `remaindays` value is returned as `NULL` because a sales velocity cannot be calculated.

## Project Files

### `BikeSale.sql`

Creates and populates the `BikeSale` database required to run the analysis.

### `inventory_longevity_cte.sql`

Calculates inventory longevity using Common Table Expressions.

### `inventory_longevity_temp_tables.sql`

Performs the same calculation using temporary tables.

## Output

Both analysis scripts return the following columns:

| Column | Description |
|---|---|
| `store_id` | Store identifier |
| `product_id` | Product identifier |
| `remaindays` | Estimated number of days the current inventory can cover |

## How to Run

1. Open `BikeSale.sql` in SQL Server Management Studio.
2. Run the script to create and populate the `BikeSale` database.
3. Open either `inventory_longevity_cte.sql` or `inventory_longevity_temp_tables.sql`.
4. Run the selected script against the `BikeSale` database.

## Notes

The result is an estimate based on the average daily sales velocity observed during each product's recorded sales period. It assumes that future sales continue at a similar rate.

Products without matching sales history remain in the output with a `NULL` value for `remaindays`.
