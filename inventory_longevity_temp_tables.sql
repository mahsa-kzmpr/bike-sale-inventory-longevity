-- Inventory longevity calculation using temporary tables

USE BikeSale;

DROP TABLE IF EXISTS #sales_speed;
DROP TABLE IF EXISTS #sales_days;
DROP TABLE IF EXISTS #sales_sum;

-- Step 1: Calculate total sales for each product in each store
SELECT
    o.store_id,
    oi.product_id,
    SUM(oi.quantity) totalqty,
    DATEDIFF(DAY, MIN(o.order_date), MAX(o.order_date)) daydiff
INTO #sales_sum
FROM sales.orders o
INNER JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.store_id,
    oi.product_id;


-- Step 2: Calculate the sales period in days
SELECT
    store_id,
    product_id,
    totalqty,
    CASE
        WHEN daydiff = 0 THEN 1
        ELSE daydiff
    END daycount
INTO #sales_days
FROM #sales_sum;


-- Step 3: Calculate daily sales velocity
SELECT
    store_id,
    product_id,
    totalqty,
    daycount,
    totalqty * 1.0 / daycount speed
INTO #sales_speed
FROM #sales_days;


-- Step 4: Join with inventory and calculate inventory longevity
SELECT
    st.store_id,
    st.product_id,
    FLOOR(st.quantity / ss.speed) remaindays
FROM production.stocks st
LEFT JOIN #sales_speed ss
    ON st.store_id = ss.store_id
    AND st.product_id = ss.product_id
ORDER BY
    st.store_id,
    st.product_id;

DROP TABLE #sales_speed;
DROP TABLE #sales_days;
DROP TABLE #sales_sum;
