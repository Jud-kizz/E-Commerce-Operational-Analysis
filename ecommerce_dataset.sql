--- 1. Create the customers table
CREATE TABLE customers(
	customer_id TEXT,
	city TEXT,
	region TEXT,
	acquisition_chanel TEXT,
	signup_date DATE,
	is_verified_phone INT
);

--- 2. Create the products table
CREATE TABLE products(
	sku_id TEXT,
	category TEXT,
	unit_price_usd NUMERIC,
	weight_kg NUMERIC,
	supplier_text TEXT
);
ALTER TABLE products RENAME COLUMN supplier_text TO supplier_tier

--- 3. Create orders table
CREATE TABLE orders(
	order_id TEXT,
	customer_id TEXT,
	sku_id TEXT,
	fulfillment_hub TEXT,
	order_timestamp TEXT,
	delivery_timestamp TEXT,
	quantity INT,
	discount_pct NUMERIC,
	order_total NUMERIC,
	currency TEXT,
	payment_method TEXT,
	order_status TEXT
);


--- To ensure the table count is correct
SELECT TO_CHAR(COUNT(*), '999,000,000') FROM orders;
SELECT TO_CHAR(COUNT(*), '999,000') FROM products;
SELECT TO_CHAR(COUNT(*), '999,000') FROM customers;

--- To preview the records of each tables
SELECT * FROM orders LIMIT 100;
SELECT * FROM products LIMIT 100;
SELECT * FROM customers LIMIT 100;

--- To check if the columns imported are in intended data types
SELECT 
	table_name,
	column_name,
	data_type
FROM information_schema.columns
WHERE table_schema = 'public'
AND table_name IN ('customers', 'products', 'orders')
ORDER BY table_name, ordinal_position;



--- CUSTOMERS TABLE---
--- To identify duplicate customer ids
SELECT COUNT(*) AS duplicated_customer_ids
FROM(
	SELECT customer_id
	FROM customers
	GROUP BY customer_id
	HAVING COUNT(*) > 1
) AS duplicate;

--- Identify missing values in customers table
SELECT COUNT(*) FILTER(
	WHERE customer_id IS NULL
) AS missing_customer_id,
	COUNT(*) FILTER (
	WHERE city IS NULL
	) AS missing_city,
	COUNT(*) FILTER(
	WHERE region IS NULL
	) AS missing_region,
	TO_CHAR(COUNT(*) FILTER(
	WHERE acquisition_chanel IS NULL
	),'999,000') AS missing_acquisition_chanel,
	COUNT(*) FILTER(
	WHERE signup_date IS NULL
	) AS missing_signup_date,
	TO_CHAR(COUNT(*) FILTER(
	WHERE is_verified_phone IS NULL
	),'999,000') AS missing_is_verified_phone
FROM customers;

--- Identify empty strings in customers table
SELECT COUNT(*) FILTER(
	WHERE TRIM(city)=''
) AS empty_city,
	COUNT(*) FILTER(
	WHERE TRIM(region)=''
	)AS empty_region,
	COUNT(*) FILTER(
	WHERE TRIM(acquisition_chanel)=''
	)AS empty_acquisition_chanel
FROM customers;

--- Examining the customers region
SELECT region,TO_CHAR(COUNT(*), '999,000')AS total_customers
FROM customers
GROUP BY region
ORDER BY total_customers DESC;

--- Examining the customers acquisition channels
SELECT acquisition_chanel, TO_CHAR(COUNT(*), '999,000')AS total_customers
FROM customers
GROUP BY acquisition_chanel
ORDER BY total_customers DESC;



--- PRODUCTS TABLE---
--- To identify duplicate product ids
SELECT COUNT(*) AS duplicated_product_ids
FROM(
	SELECT sku_id
	FROM products
	GROUP BY sku_id
	HAVING COUNT(*) > 1
) AS duplicate;

--- To check for missing values
SELECT COUNT(*) FILTER(WHERE sku_id IS NULL)AS missing_sku,
	   COUNT(*) FILTER(WHERE category IS NULL)AS missing_category,
	   COUNT(*) FILTER(WHERE unit_price_usd IS NULL)AS missing_unit_price_usd,
	   COUNT(*) FILTER(WHERE weight_kg IS NULL)AS missing_weight_kg,
	   COUNT(*) FILTER(WHERE supplier_tier IS NULL)AS missing_supplier_tier
FROM products;

--- To check for empty strings
SELECT COUNT(*) FILTER(
	WHERE TRIM(sku_id)=''
) AS empty_sku_id,
	COUNT(*) FILTER(
	WHERE TRIM(category)=''
	)AS empty_category,
	COUNT(*) FILTER(
	WHERE TRIM(supplier_tier)=''
	)AS empty_supplier_tier
FROM products;

--- To examine the categories in product table
SELECT category,TO_CHAR(COUNT(*), '999,000')AS total_products
FROM products
GROUP BY category
ORDER BY total_products DESC; 

--- To check supplier tier in product table
SELECT supplier_tier,TO_CHAR(COUNT(*), '999,000')AS total_products
FROM products
GROUP BY supplier_tier
ORDER BY total_products DESC;

--- To check product prices
SELECT MIN(unit_price_usd) AS lowest_price,
	   MAX(unit_price_usd) AS highest_price,
	   AVG(unit_price_usd) AS average_price
FROM products;

SELECT * FROM products WHERE unit_price_usd<=0;

--- To check product weight
SELECT MIN(weight_kg) AS lowest_weight,
	   MAX(weight_kg) AS highest_weight,
	   AVG(weight_kg) AS average_weight
FROM products;

SELECT * FROM products WHERE weight_kg<=0



--- ORDER TABLE---
--- To check for duplicate order id
SELECT TO_CHAR(COUNT(*),'999,000') AS duplicated_order_ids
FROM(
	SELECT order_id
	FROM orders
	GROUP BY order_id
	HAVING COUNT(*) > 1
) AS duplicate;

--- To check unique identifier for each order id
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC LIMIT 100;

--- To find the missing values
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE sku_id IS NULL) AS missing_sku_id,
    COUNT(*) FILTER (WHERE fulfillment_hub IS NULL) AS missing_hub,
    COUNT(*) FILTER (WHERE order_timestamp IS NULL) AS missing_order_date,
    TO_CHAR(COUNT(*) FILTER (WHERE delivery_timestamp IS NULL),'999,000') AS missing_delivery_date,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS missing_quantity,
    COUNT(*) FILTER (WHERE discount_pct IS NULL) AS missing_discount,
    COUNT(*) FILTER (WHERE order_total IS NULL) AS missing_order_total,
    COUNT(*) FILTER (WHERE currency IS NULL) AS missing_currency,
    COUNT(*) FILTER (WHERE payment_method IS NULL) AS missing_payment,
    COUNT(*) FILTER (WHERE order_status IS NULL) AS missing_status
FROM orders;

--- To check for empty values
SELECT
    COUNT(*) FILTER (WHERE TRIM(order_id) = '') AS empty_order_id,
    COUNT(*) FILTER (WHERE TRIM(customer_id) = '') AS empty_customer_id,
    COUNT(*) FILTER (WHERE TRIM(sku_id) = '') AS empty_sku,
    COUNT(*) FILTER (WHERE TRIM(fulfillment_hub) = '') AS empty_hub,
    COUNT(*) FILTER (WHERE TRIM(order_timestamp) = '') AS empty_order_date,
    COUNT(*) FILTER (WHERE TRIM(delivery_timestamp) = '') AS empty_delivery_date,
    COUNT(*) FILTER (WHERE TRIM(currency) = '') AS empty_currency,
    COUNT(*) FILTER (WHERE TRIM(payment_method) = '') AS empty_payment,
    COUNT(*) FILTER (WHERE TRIM(order_status) = '') AS empty_status
FROM orders;

--- To examine the order statuses
SELECT order_status,TO_CHAR(COUNT(*), '999,000,000')AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC; ---the returned order proportion is returned order divided by completed order multiplied by 100 which is 16.19%


--- To examine the payment methods
SELECT payment_method,TO_CHAR(COUNT(*), '999,000')AS total_orders
FROM orders
GROUP BY payment_method
ORDER BY total_orders DESC;

---To check the quantity range
SELECT
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity,
    AVG(quantity) AS average_quantity
FROM orders;
SELECT * FROM orders WHERE quantity <= 0 LIMIT 100;

--- To check the discount range
SELECT
    MIN(discount_pct) AS minimum_discount,
    MAX(discount_pct) AS maximum_discount,
    AVG(discount_pct) AS average_discount
FROM orders;
SELECT * FROM orders WHERE discount_pct < 0 OR discount_pct > 0.40; ---to ensure the discount is not outside expeted range(0-40%)

--- To check the order totals
SELECT
    MIN(order_total) AS minimum_order_total,
    TO_CHAR(MAX(order_total),'999,000,000') AS maximum_order_total,
    TO_CHAR(AVG(order_total),'999,000.000') AS average_order_total,
    TO_CHAR(SUM(order_total),'999,000,000,000.000') AS total_recorded_order_value
FROM orders;
SELECT * FROM orders WHERE order_total <= 0;

--- To examine order dates
SELECT
    MIN(order_timestamp) AS earliest_order,
    MAX(order_timestamp) AS latest_order,
    MIN(delivery_timestamp) AS earliest_delivery,
    MAX(delivery_timestamp) AS latest_delivery
FROM orders;

--- To identify orders where delivery occured before the order was placed
SELECT * FROM orders
WHERE delivery_timestamp IS NOT NULL
AND delivery_timestamp < order_timestamp LIMIT 100;



--- To find the duplicate order id with conflicting information
SELECT
    order_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT ROW(
        customer_id,
        sku_id,
        fulfillment_hub,
        order_timestamp,
        delivery_timestamp,
        quantity,
        discount_pct,
        order_total,
        currency,
        payment_method,
        order_status
    )) AS distinct_versions
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1
AND COUNT(DISTINCT ROW(
        customer_id,
        sku_id,
        fulfillment_hub,
        order_timestamp,
        delivery_timestamp,
        quantity,
        discount_pct,
        order_total,
        currency,
        payment_method,
        order_status
    )) > 1;

SELECT * FROM orders WHERE order_id = '2609-1XQ9YB7Q'
--- duplicate order id collision and investigation is needed, it appears twice but associated with two different customers,products, fulfillment hubs,orderdates, payment methods, and transaction amounts with two different order status


--- To check if a negative quantities occurs in either completed or returned orders or both
SELECT order_status,
    TO_CHAR(COUNT(*),'999,000') AS affected_orders,
    TO_CHAR(SUM(quantity),'999,000') AS total_quantity
FROM orders
WHERE quantity <= 0
GROUP BY order_status;
--- negative quantities appear in both order types and this calls for investigation.



--- To establish if a missing delivery timestamps is focused among either type of orders
SELECT order_status,
    TO_CHAR(COUNT(*),'999,000') AS orders_without_delivery
FROM orders
WHERE delivery_timestamp IS NULL
GROUP BY order_status;
--- there are completed orders with no delivery timestamp(need to understand what completed means for the business i.e payment completed or delivery completed or order processing completed)



--- To confirm time format
SELECT CASE
        WHEN order_timestamp LIKE '__/__/____'
            THEN 'DD/MM/YYYY'
        WHEN order_timestamp LIKE '____-__-__ __:__:__'
            THEN 'YYYY-MM-DD HH:MM:SS'
        ELSE 'Other/Unrecognised'
    END AS date_format,
    TO_CHAR(COUNT(*),'999,000,000') AS total_records
FROM orders
GROUP BY date_format;

--- A consistent time format is necessary before running a time based analysis

ALTER TABLE orders
ADD COLUMN order_timestamp_clean TIMESTAMP;

UPDATE orders SET order_timestamp_clean = CASE
        WHEN order_timestamp LIKE '__/__/____'
        THEN TO_TIMESTAMP(order_timestamp, 'DD/MM/YYYY')
        WHEN order_timestamp LIKE '____-__-__ __:__:__'
        THEN TO_TIMESTAMP(order_timestamp, 'YYYY-MM-DD HH24:MI:SS')
        ELSE NULL
    END;

SELECT
    COUNT(*) AS total_records,
    COUNT(order_timestamp_clean) AS converted_records,
    COUNT(*) - COUNT(order_timestamp_clean) AS unconverted_records
FROM orders; ---to ensure all order timestamp has been converted.




--- WEST_AFRICA REFUNDS TABLE -----

CREATE TABLE west_africa_refunds (
    order_ref TEXT,
    hub_location TEXT,
    refund_amount NUMERIC(15,2),
    curr TEXT,
    return_reason TEXT,
    restocked_flag TEXT
);

SELECT TO_CHAR(COUNT(*),'999,000') AS total_records FROM west_africa_refunds;
SELECT * FROM west_africa_refunds LIMIT 100;


--- To check for duplicates
SELECT COUNT(*) AS duplicated_order_ref
FROM(
	SELECT order_ref
	FROM west_africa_refunds
	GROUP BY order_ref
	HAVING COUNT(*) > 1
) AS duplicate;

--- To check for missing values
SELECT TO_CHAR(COUNT(*),'999,000') AS total_records,
       COUNT(*)-COUNT(order_ref) AS missing_order_ref,
       COUNT(*)-COUNT(hub_location) AS missing_hub_location,
       COUNT(*)-COUNT(refund_amount) AS missing_refund_amount,
       COUNT(*)-COUNT(curr) AS missing_currency,
       TO_CHAR(COUNT(*)-COUNT(return_reason),'999,000') AS missing_return_reason,
       TO_CHAR(COUNT(*)-COUNT(restocked_flag),'999,000') AS missing_restocked_flag
FROM west_africa_refunds;

--- To check for empty or null strings
SELECT COUNT(*)FILTER(WHERE TRIM(order_ref) = '') AS empty_order_ref,
       COUNT(*)FILTER(WHERE TRIM(hub_location) = '') AS empty_hub_location,
       COUNT(*)FILTER(WHERE TRIM(curr) = '') AS empty_currency,
       COUNT(*)FILTER(WHERE TRIM(return_reason) = '') AS empty_return_reason,
       COUNT(*)FILTER(WHERE TRIM(restocked_flag) = '') AS empty_restocked_flag
FROM west_africa_refunds;

--- To check for refund amount
SELECT TO_CHAR(COUNT(*),'999,000') AS total_records,
    MIN(refund_amount) AS minimum_refund,
    TO_CHAR(MAX(refund_amount),'999,000,000') AS maximum_refund,
    TO_CHAR(ROUND(AVG(refund_amount), 2),'999,000.000') AS average_refund,
    TO_CHAR(SUM(refund_amount),'999,000,000,000.000') AS total_refund_amount
FROM west_africa_refunds;


--- Examine the currency distribution
SELECT curr,TO_CHAR(COUNT(*),'999,000') AS total_records,
			TO_CHAR(ROUND(SUM(refund_amount), 2),'999,000,000,000') AS total_refunds,
    		TO_CHAR(ROUND(AVG(refund_amount), 2),'999,000.000') AS average_refund
FROM west_africa_refunds
GROUP BY curr
ORDER BY total_records DESC;
--This is to know the exact currencies with which records belonging to each---


--- To identify hub loction distribution
SELECT hub_location,
TO_CHAR(COUNT(*),'999,000') AS total_records
FROM west_africa_refunds
GROUP BY hub_location
ORDER BY total_records DESC;

--- To identify reasons for return
SELECT return_reason,
TO_CHAR(COUNT(*),'999,000') AS total_records
FROM west_africa_refunds
GROUP BY return_reason
ORDER BY total_records DESC;

--- To ensure the restocked flag values are consistent and no other value exist
SELECT restocked_flag,
TO_CHAR(COUNT(*),'999,000') AS total_records
FROM west_africa_refunds
GROUP BY restocked_flag
ORDER BY total_records DESC;

--- To investigate the top 10 largest refund amount
SELECT
    order_ref,
    hub_location,
    TO_CHAR(refund_amount,'999,000,000.000'),
    curr,
    return_reason,
    restocked_flag
FROM west_africa_refunds
ORDER BY refund_amount DESC LIMIT 10;

--- To compare refund to order comparison
SELECT
    r.order_ref,
    TO_CHAR(r.refund_amount,'999,000,000.00'),
    r.curr AS refund_currency,
    TO_CHAR(o.order_total,'999,000,000.00'),
    o.currency AS order_currency,
    o.order_status
FROM west_africa_refunds r
LEFT JOIN orders o
    ON r.order_ref = o.order_id
ORDER BY r.refund_amount DESC LIMIT 20;
--- order 15&16 appears twice 

--- To investigate order 15&16
SELECT * FROM orders WHERE order_id ='2608-1B6E0388';

--- To check the entire dataset rather than the top 10 largest refunds
WITH order_summary AS (SELECT order_id,COUNT(*) AS order_records,
        COUNT(DISTINCT order_total) AS distinct_amounts,
        COUNT(DISTINCT currency) AS distinct_currencies,
        COUNT(DISTINCT order_status) AS distinct_statuses,
        MIN(order_total) AS order_total,
        MIN(currency) AS order_currency,
        MIN(order_status) AS order_status
FROM orders
GROUP BY order_id
),
refund_validation AS (SELECT
        r.order_ref,
        r.refund_amount,
        r.curr,
        o.order_records,
        o.distinct_amounts,
        o.distinct_currencies,
        o.distinct_statuses,
        o.order_total,
        o.order_currency,
        o.order_status
    FROM west_africa_refunds r
    LEFT JOIN order_summary o
        ON r.order_ref = o.order_id
)
SELECT TO_CHAR(COUNT(*),'999,000') AS total_refund_records,
       COUNT(*) FILTER (
       WHERE order_records IS NULL) AS unmatched_refunds,
       TO_CHAR(COUNT(*) FILTER (
       WHERE order_records > 1),'9,000') AS refunds_with_multiple_order_matches,
       COUNT(*) FILTER (
       WHERE order_records = 1 AND refund_amount <> order_total) AS amount_mismatches,
       COUNT(*) FILTER (
       WHERE order_records = 1
       AND curr <> order_currency) AS currency_mismatches,
       COUNT(*) FILTER (
       WHERE order_records = 1
       AND order_status <> 'Returned') AS orders_not_marked_returned
FROM refund_validation;
--- there are 1,780 refunds with multiple order matches----



--- EAST AFRICA REFUNDS TABLE----

CREATE TABLE east_africa_refunds (
    ORDER_ID TEXT,
    city_hub TEXT,
    amount_refunded NUMERIC(15,2),
    reason_code TEXT,
    processed_by TEXT
);

SELECT TO_CHAR(COUNT(*),'999,000') AS total_records FROM east_africa_refunds;

--- To check for duplicates
SELECT COUNT(*) AS duplicated_order_ref
FROM(
	SELECT order_id
	FROM east_africa_refunds
	GROUP BY order_id
	HAVING COUNT(*) > 1
) AS duplicate;

--- To check for missing values
SELECT
    COUNT(*)FILTER(WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*)FILTER(WHERE city_hub IS NULL) AS missing_city_hub,
    COUNT(*)FILTER(WHERE amount_refunded IS NULL) AS missing_amount_refunded,
    COUNT(*)FILTER(WHERE reason_code IS NULL) AS missing_reason_code,
    TO_CHAR(COUNT(*)FILTER(WHERE processed_by IS NULL),'999,000') AS missing_processed_by
FROM east_africa_refunds;

--- To check for empty strings
SELECT
    COUNT(*)FILTER(WHERE TRIM(order_id) = '') AS empty_order_id,
    COUNT(*)FILTER(WHERE TRIM(city_hub) = '') AS empty_city_hub,
    COUNT(*)FILTER(WHERE TRIM(reason_code) = '') AS empty_reason_code,
    COUNT(*)FILTER(WHERE TRIM(processed_by) = '') AS empty_processed_by
FROM east_africa_refunds;

--- Examine the statistics of refund amount
SELECT TO_CHAR(COUNT(*),'999,000.00') AS total_records,
    MIN(amount_refunded) AS minimum_refund,
    TO_CHAR(MAX(amount_refunded),'999,000,000') AS maximum_refund,
    TO_CHAR(ROUND(AVG(amount_refunded), 2),'999,000.00') AS average_refund,
    TO_CHAR(ROUND(SUM(amount_refunded), 2),'999,000,000,000.00') AS total_refund_amount,
    COUNT(*)FILTER(WHERE amount_refunded <= 0)AS non_positive_refunds
FROM east_africa_refunds;

--- To check the top 10 highest refund 
SELECT
    order_id,
    city_hub,
    TO_CHAR(amount_refunded,'999,000,000.00'),
    reason_code,
    processed_by
FROM east_africa_refunds
ORDER BY amount_refunded DESC LIMIT 10;

--- To investigate refund reasons to know which occurs the most
SELECT reason_code,TO_CHAR(COUNT(*),'999,000') AS refund_records,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),2) AS percentage
FROM east_africa_refunds
GROUP BY reason_code
ORDER BY refund_records DESC;

--- To know which hubs had the most refund records
SELECT city_hub,TO_CHAR(COUNT(*),'999,000') AS refund_records,
    TO_CHAR(ROUND(AVG(amount_refunded), 2),'999,000.00') AS average_refund,
    MIN(amount_refunded) AS minimum_refund,
    TO_CHAR(MAX(amount_refunded),'999,000,000.00') AS maximum_refund
FROM east_africa_refunds
GROUP BY city_hub
ORDER BY refund_records DESC;

--- To ivestigate the distribution of missing refunds
SELECT COALESCE(processed_by, 'Missing') AS processor,
    TO_CHAR(COUNT(*),'999,000') AS refund_records,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),2) AS percentage
FROM east_africa_refunds
GROUP BY processed_by
ORDER BY refund_records DESC;

--- Check refund references against orders 
WITH order_summary AS (SELECT order_id,COUNT(*) AS order_records,
        COUNT(DISTINCT order_total) AS distinct_amounts,
        COUNT(DISTINCT currency) AS distinct_currencies,
        COUNT(DISTINCT order_status) AS distinct_statuses,
        MIN(order_total) AS order_total,
        MIN(currency) AS order_currency,
        MIN(order_status) AS order_status
FROM orders
GROUP BY order_id
),
refund_validation AS (SELECT
        r.order_id,
        r.amount_refunded,
        r.city_hub,
        o.order_records,
        o.distinct_amounts,
        o.distinct_currencies,
        o.distinct_statuses,
        o.order_total,
        o.order_currency,
        o.order_status
FROM east_africa_refunds r
LEFT JOIN order_summary o
ON r.order_id = o.order_id
)
SELECT TO_CHAR(COUNT(*),'999,000') AS total_refund_records,
COUNT(*)FILTER(WHERE order_records IS NULL) AS unmatched_refunds,
TO_CHAR(COUNT(*)FILTER(WHERE order_records > 1),'9,000') AS refunds_with_multiple_order_matches,
COUNT(*)FILTER(WHERE order_records = 1 AND amount_refunded <> order_total)AS amount_mismatches,
COUNT(*)FILTER(WHERE order_records = 1 AND order_status <> 'Returned')AS orders_not_marked_returned
FROM refund_validation;
--- There are 1,754 order records with multiple match records---




--- SOUTHERN-NORTH AFRICA REFUNDS TABLE----
CREATE TABLE southern_north_refunds (
    transaction_id TEXT,
    hub TEXT,
    refund_val NUMERIC(18,2),
    currency_code VARCHAR(3),
    dispute_notes TEXT
);
SELECT TO_CHAR(COUNT(*),'999,000')AS total_records From southern_north_refunds;
SELECT * FROM southern_north_refunds LIMIT 50;


--- To check for duplicates
SELECT COUNT(*) AS duplicated_transaction_ref
FROM(
	SELECT transaction_id
	FROM southern_north_refunds
	GROUP BY transaction_id
	HAVING COUNT(*) > 1
) AS duplicate;

--- To check for missing values
SELECT
    COUNT(*)FILTER(WHERE transaction_id IS NULL) AS missing_transaction_id,
    COUNT(*)FILTER(WHERE hub IS NULL) AS missing_hub,
    COUNT(*)FILTER(WHERE refund_val IS NULL) AS missing_refund_val,
    COUNT(*)FILTER(WHERE currency_code IS NULL) AS missing_currency_code,
    TO_CHAR(COUNT(*)FILTER(WHERE dispute_notes IS NULL),'999,000') AS missing_dispute_notes
FROM southern_north_refunds;

--- To check for empty strings
SELECT
    COUNT(*)FILTER(WHERE TRIM(transaction_id) = '') AS empty_transaction_id,
    COUNT(*)FILTER(WHERE TRIM(hub) = '') AS empty_hub,
    COUNT(*)FILTER(WHERE TRIM(currency_code) = '') AS empty_currency_code,
    COUNT(*)FILTER(WHERE TRIM(dispute_notes) = '') AS empty_dispute_notes
FROM southern_north_refunds;

--- Examine the statistics of refund amount
SELECT TO_CHAR(COUNT(*),'999,000') AS total_records,
    MIN(refund_val) AS minimum_refund,
    TO_CHAR(MAX(refund_val),'999,000') AS maximum_refund,
    TO_CHAR(ROUND(AVG(refund_val), 2),'9,000.00') AS average_refund,
    TO_CHAR(ROUND(SUM(refund_val), 2),'999,000,000.000') AS total_refund_amount,
    COUNT(*)FILTER(WHERE refund_val <= 0)AS non_positive_refunds
FROM southern_north_refunds;

--- To check the top 10 highest refund 
SELECT
    transaction_id,
    hub,
    TO_CHAR((refund_val),'999,000.00') AS refund_val,
    currency_code,
    dispute_notes
FROM southern_north_refunds
ORDER BY refund_val DESC LIMIT 10;

--- To investigate refund reasons to know which occurs the most
SELECT dispute_notes,TO_CHAR(COUNT(*),'999,000') AS refund_records,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),2) AS percentage
FROM southern_north_refunds
GROUP BY dispute_notes
ORDER BY refund_records DESC;

--- To know which hubs had the most refund records
SELECT hub,TO_CHAR(COUNT(*),'999,000') AS refund_records,
    TO_CHAR(ROUND(AVG(refund_val), 2),'9,000.00') AS average_refund,
    MIN(refund_val) AS minimum_refund,
    TO_CHAR(MAX(refund_val),'999,000.00') AS maximum_refund
FROM southern_north_refunds
GROUP BY hub
ORDER BY refund_records DESC;

--- Examine the currency distribution
SELECT currency_code,TO_CHAR(COUNT(*),'999,000') AS total_records,
			TO_CHAR(ROUND(SUM(refund_val), 2),'999,000,000') AS total_refunds,
    		TO_CHAR(ROUND(AVG(refund_val), 2),'999,000.000') AS average_refund
FROM southern_north_refunds
GROUP BY currency_code
ORDER BY total_records DESC;

--- To compare refund to order comparison
SELECT
    r.transaction_id,
    TO_CHAR(r.refund_val,'999,000.00') AS refund_val,
    r.currency_code AS refund_currency,
    TO_CHAR(o.order_total,'999,000.00') AS order_total,
    o.currency AS order_currency,
    o.order_status
FROM southern_north_refunds r
LEFT JOIN orders o
    ON r.transaction_id = o.order_id
ORDER BY r.refund_val DESC LIMIT 20;

--- To check the entire dataset rather than the top 10 largest refunds
WITH order_summary AS (SELECT order_id,COUNT(*) AS order_records,
        COUNT(DISTINCT order_total) AS distinct_amounts,
        COUNT(DISTINCT currency) AS distinct_currencies,
        COUNT(DISTINCT order_status) AS distinct_statuses,
        MIN(order_total) AS order_total,
        MIN(currency) AS order_currency,
        MIN(order_status) AS order_status
FROM orders
GROUP BY order_id
),
refund_validation AS (SELECT
        r.transaction_id,
        r.refund_val,
        r.currency_code,
        o.order_records,
        o.distinct_amounts,
        o.distinct_currencies,
        o.distinct_statuses,
        o.order_total,
        o.order_currency,
        o.order_status
    FROM southern_north_refunds r
    LEFT JOIN order_summary o
        ON r.transaction_id = o.order_id
)
SELECT TO_CHAR(COUNT(*),'999,000') AS total_refund_records,
       COUNT(*) FILTER (
       WHERE order_records IS NULL) AS unmatched_refunds,
       TO_CHAR(COUNT(*) FILTER (
       WHERE order_records > 1),'9,000') AS refunds_with_multiple_order_matches,
       COUNT(*) FILTER (
       WHERE order_records = 1 AND refund_val <> order_total) AS amount_mismatches,
       COUNT(*) FILTER (
       WHERE order_records = 1
       AND currency_code <> order_currency) AS currency_mismatches,
       COUNT(*) FILTER (
       WHERE order_records = 1
       AND order_status <> 'Returned') AS orders_not_marked_returned
FROM refund_validation;
---There are 1,363 transactions with multiple order matches---

--- To check if the 1,363 refunds have consistentduplicate order or not
WITH order_summary AS (SELECT order_id,COUNT(*) AS order_records,
        COUNT(DISTINCT order_total) AS distinct_amounts,
        COUNT(DISTINCT currency) AS distinct_currencies,
        COUNT(DISTINCT order_status) AS distinct_statuses
    FROM orders
    GROUP BY order_id
)
SELECT
    COUNT(*) AS affected_refund_records,
    COUNT(*) FILTER (
        WHERE distinct_amounts = 1
          AND distinct_currencies = 1
          AND distinct_statuses = 1
    ) AS consistent_multiple_matches,
    COUNT(*) FILTER (
        WHERE distinct_amounts > 1
           OR distinct_currencies > 1
           OR distinct_statuses > 1
    ) AS conflicting_multiple_matches
FROM southern_north_refunds r
JOIN order_summary o
    ON r.transaction_id = o.order_id
WHERE o.order_records > 1;
--- One refund links to something else which needs to be investigated---

--- To investigate the conflicting refund reference
WITH order_summary AS (SELECT order_id,COUNT(*) AS order_records,
        COUNT(DISTINCT order_total) AS distinct_amounts,
        COUNT(DISTINCT currency) AS distinct_currencies,
        COUNT(DISTINCT order_status) AS distinct_statuses
    FROM orders
    GROUP BY order_id
),
conflicting_refs AS (
    SELECT o.order_id
    FROM order_summary o
    JOIN southern_north_refunds r
        ON r.transaction_id = o.order_id
    WHERE o.order_records > 1
      AND (o.distinct_amounts > 1
          OR o.distinct_currencies > 1
          OR o.distinct_statuses > 1)
)
SELECT
    r.transaction_id,
    r.hub,
    r.refund_val,
    r.currency_code AS refund_currency,
    r.dispute_notes,
    o.customer_id,
    o.sku_id,
    o.fulfillment_hub,
    o.order_timestamp,
    o.delivery_timestamp,
    o.quantity,
    o.order_total,
    o.currency AS order_currency,
    o.order_status
FROM southern_north_refunds r
JOIN conflicting_refs c
    ON r.transaction_id = c.order_id
JOIN orders o
    ON r.transaction_id = o.order_id
ORDER BY r.transaction_id;
--- The conflicting reference is transaction_id: 2609-1XQ9YB7Q which is attached to two completely different order records---
--- This id needs to be reviewed---

--- To know the currencies for east_africa_refunds
WITH order_summary AS (
    SELECT
        order_id,
        COUNT(DISTINCT currency) AS currency_count,
        MIN(currency) AS order_currency
    FROM orders
    GROUP BY order_id
)
SELECT
    r.city_hub,
    o.order_currency,
    COUNT(*) AS refund_records
FROM east_africa_refunds r
JOIN order_summary o
    ON r.order_id = o.order_id
WHERE o.currency_count = 1
GROUP BY
    r.city_hub,
    o.order_currency
ORDER BY
    r.city_hub,
    refund_records DESC;



--- Create a unified refunds table---
CREATE TABLE unified_refunds (
    order_id TEXT,
    hub TEXT,
    refund_amount NUMERIC(18,2),
    currency TEXT,
    refund_reason_raw TEXT,
    refund_reason_type TEXT,
    restock_flag TEXT,
    processed_by TEXT,
    source_region TEXT,
    source_file TEXT
);



--- TO COMBINE THE THREE REGIONAL TABLES---
INSERT INTO unified_refunds (
    order_id,
    hub,
    refund_amount,
    currency,
    refund_reason_raw,
    refund_reason_type,
    restock_flag,
    processed_by,
    source_region,
    source_file
)

-- WEST AFRICA
SELECT
    order_ref,
    huB_location,
    refund_amount,
    curr,
    return_reason,
    'Return Reason',
    restocked_flag,
    NULL,
    'West Africa',
    'west_africa_refunds'
FROM west_africa_refunds
UNION ALL

-- EAST AFRICA
SELECT
    r.order_id,
    r.city_hub,
    r.amount_refunded,
    o.order_currency,
    r.reason_code,
    'Reason Code',
    NULL,
    r.processed_by,
    'East Africa',
    'east_africa_refunds'
FROM east_africa_refunds r
JOIN (SELECT order_id,MIN(currency) AS order_currency
FROM orders
GROUP BY order_id
HAVING COUNT(DISTINCT currency) = 1) o
ON r.order_id = o.order_id
UNION ALL

-- SOUTHERN/NORTH AFRICA
SELECT
    transaction_id,
    hub,
    refund_val,
    currency_code,
    dispute_notes,
    'Dispute Note',
    NULL,
    NULL,
    'Southern/North Africa',
    'southern_north_refunds'
FROM southern_north_refunds;

--- To verify the unified table
SELECT source_region,TO_CHAR(COUNT(*),'999,000') AS total_refunds,
    COUNT(*) FILTER (WHERE currency IS NULL) AS missing_currency,
    COUNT(*) FILTER (WHERE refund_amount IS NULL) AS missing_amount
FROM unified_refunds
GROUP BY source_region
UNION ALL
SELECT 
'ALL REGIONS', 
	TO_CHAR(COUNT(*),'999,000'),
    COUNT(*) FILTER (WHERE currency IS NULL),
    COUNT(*) FILTER (WHERE refund_amount IS NULL)
FROM unified_refunds;


--- To check currency distribution
SELECT source_region,currency,
TO_CHAR(COUNT(*),'999,000') AS refund_records
FROM unified_refunds
GROUP BY source_region, currency
ORDER BY source_region, currency;



--- TO CLEAN THE ORDERS TABLE BY CREATING A SEPARATE CLEANED ORDERS TABLE
CREATE TABLE orders_clean AS
SELECT DISTINCT
    order_id,
    customer_id,
    sku_id,
    fulfillment_hub,
    order_timestamp,
    delivery_timestamp,
    quantity,
    discount_pct,
    order_total,
    currency,
    payment_method,
    order_status,
    order_timestamp_clean
FROM orders;

--- To verify cleaned order table
SELECT
    COUNT(*) AS cleaned_total_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_order_id_rows
FROM orders_clean;

--- To confirm if the conflicting record ('2609-1XQ9YB7Q') remains
SELECT *FROM orders_clean WHERE order_id = '2609-1XQ9YB7Q';

--- Adding data quality flags---
--This is to identify a potential data quality problem withoutdeleting original values--

ALTER TABLE orders_clean
ADD COLUMN duplicate_order_id_flag BOOLEAN DEFAULT FALSE;
ALTER TABLE orders_clean
ADD COLUMN missing_delivery_flag BOOLEAN DEFAULT FALSE;
ALTER TABLE orders_clean
ADD COLUMN invalid_quantity_flag BOOLEAN DEFAULT FALSE;

-- Flag order IDs appearing more than once
UPDATE orders_clean o
SET duplicate_order_id_flag = TRUE
WHERE order_id IN (
    SELECT order_id
    FROM orders_clean
    GROUP BY order_id
    HAVING COUNT(*) > 1
);

-- Flag missing delivery timestamps
UPDATE orders_clean
SET missing_delivery_flag = TRUE
WHERE delivery_timestamp IS NULL;

-- Flag zero or negative quantities
UPDATE orders_clean
SET invalid_quantity_flag = TRUE
WHERE quantity <= 0;

--- Investigating negative quantity records and their products---
SELECT
    o.order_id,
    o.order_status,
    o.sku_id,
    p.category,
    p.unit_price_usd,
    o.quantity,
    o.discount_pct,
    TO_CHAR(o.order_total,'999,000,000')AS order_total,
    o.currency,
    o.payment_method,
    o.fulfillment_hub,
    o.order_timestamp_clean
FROM orders_clean o
LEFT JOIN products p
    ON o.sku_id = p.sku_id
WHERE o.quantity = -1
ORDER BY o.order_total DESC
LIMIT 30;
--- Negative quantities appear with positive order totals and the top 30 shows they are completed orders although this doesn't mean all negative quantity are completed order---

--- Checking the negative quantities against products categories
SELECT
    o.order_status,
    p.category,
    TO_CHAR(COUNT(*),'9,000') AS negative_quantity_records,
    TO_CHAR(COUNT(DISTINCT o.sku_id),'9,000') AS distinct_products,
    ROUND(COUNT(*) * 100.0 /
	SUM(COUNT(*)) OVER (PARTITION BY o.order_status),2)AS percentage_within_status
FROM orders_clean o
LEFT JOIN products p
    ON o.sku_id = p.sku_id
WHERE o.quantity <= 0
GROUP BY o.order_status, p.category
ORDER BY o.order_status,negative_quantity_records DESC;
--- It spreads across the 5 categories but not evenly distributed---

--- To calculate the negative quantity rate against each individual product category
SELECT o.order_status,p.category,
TO_CHAR(COUNT(*),'999,000') AS total_orders,
TO_CHAR(COUNT(*)FILTER(WHERE o.quantity <= 0),'9,000') AS negative_quantity_orders,
TO_CHAR(COUNT(*)FILTER(WHERE o.quantity > 0),'999,000') AS positive_quantity_orders,
ROUND(COUNT(*)FILTER(WHERE o.quantity <= 0) * 100.0 / COUNT(*),2) AS negative_quantity_rate
FROM orders_clean o
JOIN products p
    ON o.sku_id = p.sku_id
GROUP BY o.order_status,p.category
ORDER BY o.order_status,negative_quantity_rate DESC;
--- Investigate positive orders with negative quantities---
--- There are negative quantities both in the completed and returned orders(Invalid quality flag)---

--- To check if there is a relationship between negative quantity and a refund
SELECT o.order_status,
TO_CHAR(COUNT(*),'999,000') AS negative_quantity_orders,
TO_CHAR(COUNT(u.order_id),'9,000') AS matching_refund_records,
TO_CHAR(COUNT(*)FILTER(WHERE u.order_id IS NULL),'999,000') AS orders_without_refund_record,
ROUND(COUNT(u.order_id) * 100.0 / COUNT(*),2) AS refund_match_percentage
FROM orders_clean o
LEFT JOIN unified_refunds u
    ON o.order_id = u.order_id
WHERE o.quantity = -1
GROUP BY o.order_status
ORDER BY o.order_status;
--- All completed orders with -ve quantity orders have no refund records---

--- compare negative and positive quantities against order status to know if all the -ve quantities are associated with returned orders
SELECT o.order_status,CASE
WHEN o.quantity < 0 THEN 'Negative quantity'
WHEN o.quantity = 0 THEN 'Zero quantity'
ELSE 'Positive quantity'
END AS quantity_type,
COUNT(*) AS total_orders,
COUNT(*)FILTER(WHERE EXISTS (SELECT 1
FROM unified_refunds u
WHERE u.order_id = o.order_id)
) AS orders_with_refunds,
COUNT(*) FILTER (
WHERE NOT EXISTS (SELECT 1
FROM unified_refunds u
WHERE u.order_id = o.order_id)
) AS orders_without_refunds,
ROUND(COUNT(*) FILTER (
WHERE EXISTS (SELECT 1
FROM unified_refunds u
WHERE u.order_id = o.order_id
)) * 100.0 / COUNT(*),2) AS refund_match_percentage
FROM orders_clean o
GROUP BY o.order_status,quantity_type
ORDER BY o.order_status,quantity_type;

--- checking duplicates in the customer table
SELECT COUNT(*) AS duplicate_customer_ids,
SUM(record_count - 1) AS excess_records,
COUNT(*)FILTER(WHERE distinct_versions > 1) AS conflicting_customer_ids
FROM (
SELECT customer_id,
COUNT(*) AS record_count,
COUNT(DISTINCT (
            city,
            region,
            acquisition_chanel,
            signup_date,
            is_verified_phone
        )) AS distinct_versions
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1
) duplicates;
--- This shows all unmatched order records belong to one customer---

--- Inspecting the duplicate customer ids
SELECT
    customer_id,
    city,
    region,
    acquisition_chanel,
    signup_date,
    is_verified_phone
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1)
ORDER BY customer_id, signup_date;
--- the duplicates shows that these are genuine conflicts not just a duplicated row---

---The unmatched customer id
SELECT
    TO_CHAR(COUNT(*),'999,000') AS unmatched_order_records,
    COUNT(DISTINCT o.customer_id) AS distinct_unmatched_customer_ids
FROM orders_clean o
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c
    WHERE c.customer_id = o.customer_id
);

--- To identify the unmatched customer id
SELECT
    o.customer_id,
    TO_CHAR(COUNT(*),'999,000') AS affected_orders
FROM orders_clean o
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c
    WHERE c.customer_id = o.customer_id
)
GROUP BY o.customer_id;


---Create a cleaned customer table to keep original records
CREATE TABLE customers_clean AS
WITH ranked_customers AS (
    SELECT
        customer_id,
        city,
        region,
        acquisition_chanel,
        signup_date,
        is_verified_phone,
COUNT(*) OVER (PARTITION BY customer_id) AS id_record_count,
ROW_NUMBER() OVER (PARTITION BY customer_id
ORDER BY signup_date ASC,is_verified_phone DESC NULLS LAST,
acquisition_chanel ASC NULLS LAST,
city ASC,
region ASC
) AS row_num
FROM customers
)
SELECT
    customer_id,
    city,
    region,
    acquisition_chanel,
    signup_date,
    is_verified_phone,
    (id_record_count > 1) AS duplicate_customer_id_flag
FROM ranked_customers
WHERE row_num = 1;

--- To verify the clean customer tables
SELECT
    TO_CHAR(COUNT(*),'999,000') AS total_customer_records,
    TO_CHAR(COUNT(DISTINCT customer_id),'999,000') AS unique_customer_ids,
    COUNT(*)FILTER(WHERE duplicate_customer_id_flag = TRUE
    ) AS flagged_duplicate_customers
FROM customers_clean;

--- To ensure the order and the customer match using the newly created customer_clean table
SELECT
    TO_CHAR(COUNT(*),'999,000,000') AS total_order_records,
    TO_CHAR(COUNT(c.customer_id),'999,000,000') AS matched_customer_records,
    TO_CHAR(COUNT(*) FILTER (WHERE c.customer_id IS NULL),'999,000') AS unmatched_customer_records
FROM orders_clean o
LEFT JOIN customers_clean c
    ON o.customer_id = c.customer_id;
--- The unmatched customer records belongs to one particular order id---



--- TO CREATE THE FINAL ANALYSIS TABLE----
--- Combining the cleaned orders table with cleaned customer table with the product table---
CREATE TABLE ecommerce_final_analysis AS
SELECT
    o.*,
    c.city AS customer_city,
    c.region AS customer_region,
    c.acquisition_chanel,
    c.signup_date,
    c.is_verified_phone,
    c.duplicate_customer_id_flag,
    p.category AS product_category,
    p.unit_price_usd,
    p.weight_kg,
    p.supplier_tier
FROM orders_clean o
LEFT JOIN customers_clean c
    ON o.customer_id = c.customer_id
LEFT JOIN products p
    ON o.sku_id = p.sku_id;

--- To check the final analysis table row count
SELECT TO_CHAR(COUNT(*),'999,000,000') AS total_records,
    TO_CHAR(COUNT(DISTINCT order_id),'999,000,000') AS unique_order_ids,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids,
    COUNT(*) FILTER (
        WHERE product_category IS NULL
    ) AS unmatched_products
FROM ecommerce_final_analysis;
---Flagging the conflicting order id---



---- CASE STUDY ANALYSIS -----
--- To calculate the revenue the business generated,we need to establish the different currencies in the dataset
SELECT
    currency,
    TO_CHAR(COUNT(*),'999,000') AS order_count,
    TO_CHAR(ROUND(SUM(order_total), 2),'999,999,999,000.00') AS total_order_value,
    TO_CHAR(ROUND(AVG(order_total), 2),'999,000.00') AS average_order_value
FROM ecommerce_final_analysis
GROUP BY currency
ORDER BY total_order_value DESC;

--- To identify monthly order trends, if performance is growing or declining in each currency
SELECT
    DATE_TRUNC('month', order_timestamp_clean)::DATE AS order_month,
    currency,
    TO_CHAR(COUNT(*),'999,000') AS total_orders,
    TO_CHAR(ROUND(SUM(order_total), 2),'999,000,000,000.00') AS total_order_value,
    TO_CHAR(ROUND(AVG(order_total), 2),'999,000.00') AS average_order_value
FROM ecommerce_final_analysis
GROUP BY
    DATE_TRUNC('month', order_timestamp_clean)::DATE,
    currency
ORDER BY
    order_month,
    currency;
-- order activities increased--
-- August 2026 recorded the highest monthly activity with a total of 297,761 orders--
-- September and October had lower order volumes--
-- November 2026 is viewed as an incomplete month and has just 19,679 orders--


--- MONTHLY GROWTH RATE FOR EACH CURRENCY--
WITH monthly_sales AS (
SELECT DATE_TRUNC('month', order_timestamp_clean)::DATE AS order_month,currency,
COUNT(*) AS total_orders,
SUM(order_total) AS total_order_value
FROM ecommerce_final_analysis
GROUP BY
DATE_TRUNC('month', order_timestamp_clean)::DATE,currency),monthly_growth AS 
(SELECT
      order_month,
      currency,
      total_orders,
      LAG(total_orders) OVER (PARTITION BY currency
      ORDER BY order_month) AS previous_month_orders
      FROM monthly_sales)
SELECT
    order_month,
    currency,
    TO_CHAR(total_orders,'999,000') AS total_orders,
    TO_CHAR(previous_month_orders,'99,000') AS previous_month_orders,
    ROUND(100.0 * (total_orders - previous_month_orders)
	/ NULLIF(previous_month_orders, 0),2) AS month_on_month_growth_pct
FROM monthly_growth
ORDER BY currency, order_month;
--- This shows growth occured from november 2025-august 2026, decline started from september 2026-november 2026
--- The decline is consistent across all currencies---


--- Order status analysis
SELECT order_status,currency,
    TO_CHAR(COUNT(*),'990,000,000') AS total_orders,
    ROUND(100.0 * COUNT(*) /SUM(COUNT(*)) OVER (PARTITION BY currency),2
    ) AS percentage_of_currency_orders,
    TO_CHAR(ROUND(SUM(order_total), 2),'999,000,000,000.00') AS total_order_value,
    TO_CHAR(ROUND(AVG(order_total), 2),'999,000,000.00') AS average_order_value
FROM ecommerce_final_analysis
GROUP BY order_status,currency
ORDER BY currency, order_status;
--- using currency, the order return and completion rates can be easily calculated---
-- EGP has the highest return rate followed by NGN and KES with ZAR having the lowest return rate--
-- Most orders are completed and the returned orders are not simply low value transactions--

--- To check the overall return rate against order without currency---
SELECT order_status,
    TO_CHAR(COUNT(*),'999,000,000') AS total_orders,
    ROUND(100.0 * COUNT(*)/SUM(COUNT(*)) OVER (),2
    ) AS percentage_of_all_orders
FROM ecommerce_final_analysis
GROUP BY order_status
ORDER BY total_orders DESC;
---It matches earlier analysis and the returned orders matches what is in the unified refunds table---

--- REFUNDS ANALYSIS---
-- To check how these refund records relate to the order statuses--
SELECT o.order_status,
TO_CHAR(COUNT(*),'999,000,000') AS total_orders,
TO_CHAR(COUNT(u.order_id),'999,000') AS orders_with_refunds,
TO_CHAR(COUNT(*)FILTER(WHERE u.order_id IS NULL),'999,000,000')
AS orders_without_refunds,
ROUND(100.0 * COUNT(u.order_id) / COUNT(*),2) AS refund_record_coverage_pct
FROM ecommerce_final_analysis o
LEFT JOIN unified_refunds u
    ON o.order_id = u.order_id
   AND o.order_status = 'Returned'
GROUP BY o.order_status
ORDER BY o.order_status;
-- Every returned order has a matching refund record while completed orders has none--

--- Refund Analysis by Currency
SELECT currency,
    TO_CHAR(COUNT(*),'999,000') AS refund_count,
    TO_CHAR(ROUND(SUM(refund_amount), 2),'999,000,000,000.00') AS total_refund_amount,
    TO_CHAR(ROUND(AVG(refund_amount), 2),'999,000') AS average_refund_amount
FROM unified_refunds
GROUP BY currency
ORDER BY refund_count DESC;
-- This shows USD has the largest refund rate while NGN has the largest refund amount in its local currency--
--- All retirned orders have a matching refund records---
---- Take note:- the refund amounts are by currency and must not be added together without a currency conversion----



--- CUSTOMER RETENTION ANALYSIS ---
-- To know if customers are coming back to make additional purchases --
--- Using completed orders only, we can determine if they returned---
WITH customer_months AS (
SELECT DISTINCT customer_id,
DATE_TRUNC('month', order_timestamp_clean)::DATE AS order_month
FROM ecommerce_final_analysis
WHERE order_status = 'Completed'
AND customer_id IS NOT NULL
AND customer_id <> 'DEL-0000000'
),
customer_cohorts AS (
SELECT customer_id,
MIN(order_month) AS cohort_month
FROM customer_months
GROUP BY customer_id
),
cohort_activity AS (
    SELECT
        c.cohort_month,
        m.order_month,
        (
            EXTRACT(YEAR FROM AGE(m.order_month, c.cohort_month)) * 12
            + EXTRACT(MONTH FROM AGE(m.order_month, c.cohort_month))
        )::INT AS month_number,
        COUNT(DISTINCT m.customer_id) AS active_customers
    FROM customer_months m
    JOIN customer_cohorts c
        ON m.customer_id = c.customer_id
    GROUP BY
        c.cohort_month,
        m.order_month
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    a.month_number,
    TO_CHAR(s.cohort_size,'99,000') AS cohort_size,
    TO_CHAR(a.active_customers,'99,000') AS active_customers,
    ROUND(100.0 * a.active_customers / s.cohort_size,2) AS retention_rate_pct
FROM cohort_activity a
JOIN cohort_sizes s
    ON a.cohort_month = s.cohort_month
ORDER BY
    a.cohort_month,
    a.month_number;
--from nov2025-jun2026 customers who first purchased in later months had higher repeaat purchase rates --
--more recent months had lesser repeat purchase pattern around when the decline began--

--- To check if the monthly customer decline is consistent with completed orders ---
SELECT DATE_TRUNC('month', order_timestamp_clean)::DATE AS order_month,
TO_CHAR(COUNT(*),'999,000') AS completed_orders,
TO_CHAR(COUNT(DISTINCT customer_id),'999,000') AS unique_customers,
TO_CHAR(COUNT(*)FILTER(WHERE customer_city IS NULL),'9,000') AS unmatched_customer_records,
COUNT(*)FILTER(WHERE product_category IS NULL) AS unmatched_product_records
FROM ecommerce_final_analysis
WHERE order_status = 'Completed'
GROUP BY 1
ORDER BY 1;
--Business experienced growth between November 2025 and August 2026, followed by a decline--
--unmatched customer records also increased before the decline--



---CONNECTING THE SUPPORTING EVENT FILE---
--- CREATE THE SUPPORT EVENT TABLE ---
CREATE TABLE support_events_raw(
event_data JSONB
);

-- To load the JSONL file directly ---
COPY support_events_raw(event_data)
FROM 'C:/DAAI/support_events.jsonl'
WITH (FORMAT text);

-- To verify the import
SELECT TO_CHAR(COUNT(*),'999,000') AS total_events,
TO_CHAR(COUNT(DISTINCT event_data->>'event_id'),'999,000') AS unique_events,
COUNT(*) FILTER (WHERE event_data->>'order_id' IS NULL) AS missing_order_ids
FROM support_events_raw;

--- To check the event distribution
SELECT event_data->>'event_type' AS event_type,
TO_CHAR(COUNT(*),'90,000') AS event_count
FROM support_events_raw
GROUP BY 1
ORDER BY event_count DESC;

--- To connect the support events to the orders
-- helps to connect operational problems recorded by the support team with the real order
SELECT o.order_status,s.event_data->>'event_type' AS event_type,
TO_CHAR(COUNT(*),'99,000') AS event_count,
TO_CHAR(COUNT(DISTINCT o.order_id),'99,000') AS affected_orders
FROM support_events_raw s
JOIN orders_clean o
    ON s.event_data->>'order_id' = o.order_id
GROUP BY o.order_status,
    s.event_data->>'event_type'
ORDER BY event_type,
    o.order_status;
--- the result matches the overall returned order in order analysis above---


--- To check relationship between support_events and delivery_hub
SELECT s.event_data->'metadata'->>'hub' AS hub,
    s.event_data->>'event_type' AS event_type,
    TO_CHAR(COUNT(*),'99,000') AS event_count
FROM support_events_raw s
GROUP BY
    s.event_data->'metadata'->>'hub',
    s.event_data->>'event_type'
ORDER BY
    hub,
    event_count DESC;
--- To note some support events have no hub recorded---

--- To check support_event activity against the number of orders processed by each hub
WITH hub_orders AS (
SELECT fulfillment_hub AS hub,
COUNT(DISTINCT order_id) AS total_orders
FROM orders_clean
WHERE fulfillment_hub IS NOT NULL
GROUP BY fulfillment_hub
),
hub_events AS (
SELECT COALESCE(NULLIF(TRIM(s.event_data->'metadata'->>'hub'), ''),'Unknown') AS hub,
COUNT(*) AS total_support_events,
COUNT(DISTINCT s.event_data->>'order_id') AS affected_orders
FROM support_events_raw s
GROUP BY 1
)
SELECT
    h.hub,
    TO_CHAR(h.total_orders,'999,000') AS total_orders,
    TO_CHAR(COALESCE(e.total_support_events, 0),'99,000') AS total_support_events,
    TO_CHAR(COALESCE(e.affected_orders, 0),'99,000') AS affected_orders,
    ROUND(100.0 * COALESCE(e.affected_orders, 0)
    / NULLIF(h.total_orders, 0),2) AS support_affected_order_rate_pct
FROM hub_orders h
LEFT JOIN hub_events e
    ON LOWER(TRIM(h.hub)) = LOWER(TRIM(e.hub))
UNION ALL
SELECT
    'Unknown' AS hub,
    TO_CHAR(0,'999,000') AS total_orders,
    TO_CHAR(COALESCE(e.total_support_events, 0),'99,000') AS total_support_events,
    TO_CHAR(COALESCE(e.affected_orders, 0),'99,000') AS affected_orders,
    NULL::numeric
FROM hub_events e
WHERE e.hub = 'Unknown'
ORDER BY total_support_events DESC;
--Casablanca has the highest event rate while Lagos has the highest event volume--


--- To find out the relationship between support events and returned orders by hub
WITH order_base AS (
SELECT DISTINCT
        order_id,
        fulfillment_hub,
        order_status
FROM orders_clean
 WHERE fulfillment_hub IS NOT NULL
),
hub_status_totals AS (SELECT fulfillment_hub AS hub,order_status,
COUNT(DISTINCT order_id) AS total_orders
FROM order_base
GROUP BY fulfillment_hub,order_status
),
event_orders AS (SELECT DISTINCT s.event_data->>'order_id' AS order_id,
TRIM(s.event_data->'metadata'->>'hub') AS hub,
s.event_data->>'event_type' AS event_type
FROM support_events_raw s
WHERE NULLIF(
TRIM(s.event_data->'metadata'->>'hub'), '') IS NOT NULL
),
matched_events AS (
SELECT DISTINCT
        e.hub,
        e.event_type,
        o.order_id,
        o.order_status
FROM event_orders e
JOIN order_base o
    ON e.order_id = o.order_id
AND LOWER(e.hub) = LOWER(TRIM(o.fulfillment_hub))
),
event_summary AS (SELECT
        hub,
        event_type,
COUNT(DISTINCT order_id) AS affected_orders,
COUNT(DISTINCT order_id)
FILTER (WHERE order_status = 'Returned')AS returned_orders,
COUNT(DISTINCT order_id)
FILTER (WHERE order_status = 'Completed')AS completed_orders
FROM matched_events
GROUP BY
        hub,
        event_type
)
SELECT e.hub,
e.event_type,
TO_CHAR(e.affected_orders,'99,000') AS affected_orders,
TO_CHAR(e.completed_orders,'99,000') AS completed_orders,
TO_CHAR(e.returned_orders,'9,000') AS returned_orders,
ROUND(100.0 * e.returned_orders/NULLIF(e.affected_orders, 0),2) AS returned_order_rate_pct
FROM event_summary e
ORDER BY
    e.hub,
    returned_order_rate_pct DESC;  




--- To create a clean refund analysis for power bi ---
CREATE OR REPLACE VIEW refund_analysis AS
SELECT
    o.order_id,
    o.order_timestamp_clean,
    o.order_status,
    o.payment_method,
    o.currency,
    o.order_total,
    o.customer_region,
    o.product_category,
    r.refund_amount,
    r.refund_reason_type,
    r.refund_reason_raw,
    r.restock_flag,
    r.hub,
    r.source_region,
    r.processed_by
FROM ecommerce_final_analysis o
INNER JOIN unified_refunds r
    ON o.order_id = r.order_id
WHERE o.order_status = 'Returned';


-- 1. Total records in the refund analysis view
SELECT TO_CHAR(COUNT(*),'999,000') AS total_refund_records
FROM refund_analysis;

-- 2. Check whether order IDs are unique
SELECT
    TO_CHAR(COUNT(*),'999,000') AS total_rows,
    TO_CHAR(COUNT(DISTINCT order_id),'999,000') AS unique_order_ids
FROM refund_analysis;

-- 3. Check for missing refund amounts
SELECT TO_CHAR(COUNT(*),'999,000') AS missing_refund_amounts
FROM refund_analysis
WHERE refund_amount IS NULL;




---- To create a structured view for the support_event jsonl file
CREATE OR REPLACE VIEW support_events_analysis AS
SELECT
    event_data->>'event_id' AS event_id,
    event_data->>'order_id' AS order_id,
    event_data->>'event_type' AS event_type,
    event_data->>'tz_offset' AS tz_offset,
COALESCE(NULLIF(TRIM(event_data->'metadata'->>'hub'), ''),'Unknown') AS hub,
    event_data->'metadata'->>'payment' AS payment,
    event_data->'metadata'->>'escalation_level' AS escalation_level
FROM support_events_raw;


---TO CONNECT SUPPORT EVENT ANALYSIS TO THE MAIN E-COMMERCE FINAL ANALYSIS TABLE---
--- To verify if the using the join function would multiply event records
SELECT
    COUNT(*) AS matched_event_rows,
    COUNT(DISTINCT s.event_id) AS unique_events,
    COUNT(*) FILTER (
        WHERE o.order_id = '2609-1XQ9YB7Q'
    ) AS collision_matches
FROM support_events_analysis s
LEFT JOIN ecommerce_final_analysis o
    ON s.order_id = o.order_id;
--- it doesn't multiply events records neither does it reference the duplicates---

--- Creating the relationship between support event analysis and ecommerce analysis table
CREATE OR REPLACE VIEW support_events AS
SELECT
    s.event_id,
    s.order_id,
    s.event_type,
    s.tz_offset,
    s.hub,
    s.payment,
    s.escalation_level,
    o.order_timestamp_clean,
    COALESCE(
        NULLIF(TRIM(o.customer_region), ''),
        'Unknown Region'
    ) AS customer_region,
    o.payment_method,
    o.product_category,
    o.order_status
FROM support_events_analysis s
LEFT JOIN ecommerce_final_analysis o
    ON s.order_id = o.order_id;


SELECT
    customer_region,
    TO_CHAR(COUNT(*),'99,000') AS total_events
FROM support_events
GROUP BY customer_region
ORDER BY total_events DESC;


