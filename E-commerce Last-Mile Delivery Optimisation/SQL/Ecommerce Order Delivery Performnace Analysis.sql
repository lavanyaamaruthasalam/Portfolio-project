/* 
Project: E-COMMERCE LAST-MILE DELIVERY & FULFILLMENT PERFORMANCE ANALYSIS
Objective: Decompose the end-to-end e-commerce order fulfillment lifecycle into operational stages to identify the primary delivery bottleneck, isolate product vs. geographic drivers, evaluate distance-band and cross-state routing friction, and benchmark actual delivery performance against customer-facing SLA estimates.

KEY QUESTIONS:
1. Which fulfillment stage accounts for the largest share of total delivery time?
2. Are last-mile delays driven by specific product categories or SKU complexity?
3. How do customer destination state, seller concentration, and origin-destination corridors impact last-mile transit duration?
4. How does transit time scale across Haversine distance bands and Same-State vs.Cross-State corridors?
5. Does multi-seller or multi-item order complexity explain Approval-to-Carrier handoff delays?

Notes on analytical approcah & Data Hygiene:
• Executed in SQLite (julianday() timestamp arithmetic and Haversine formula).
• Negative timestamp durations (downstream timestamp preceding upstream timestamp) are audited explicitly and excluded from stage-average calculations while retained in raw audit checks (1,359 Approval-to-Carrier; 23 Carrier-to-Customer).
• Category-level analysis isolates single-category orders (99.2% of mapped orders) to prevent arbitrary duration attribution across multi-category baskets.
• A 3-way Category × Seller State × Customer State split was evaluated and excluded from final takeaways due to low-volume cell fragmentation.

Dataset overview & tables used:
• olist_orders_dataset (order status and lifecycle timestamps)
• olist_order_items_dataset (line items, product mapping, seller mapping)
• olist_products_dataset (product metadata and Portuguese category names)
• product_category_name_translation (English product category labels)
• olist_customers_dataset (customer state and zip code prefix)
• olist_sellers_dataset (seller state and zip code prefix)
• olist_geolocation_dataset (zip-prefix averaged latitude/longitude for distance)

TABLE RELATIONSHIPS:
- olist_orders_dataset.customer_id -> olist_customers_dataset.customer_id
- olist_order_items_dataset.order_id -> olist_orders_dataset.order_id
- olist_order_items_dataset.product_id -> olist_products_dataset.product_id
- olist_order_items_dataset.seller_id -> olist_sellers_dataset.seller_id
- olist_products_dataset.product_category_name -> product_category_name_translation.product_category_name
- olist_customers_dataset.customer_zip_code_prefix -> olist_geolocation_dataset.geolocation_zip_code_prefix (indirect many-to-many bridge; aggregated to 1 row per zip prefix before join)
- olist_sellers_dataset.seller_zip_code_prefix -> olist_geolocation_dataset.geolocation_zip_code_prefix (indirect many-to-many bridge; aggregated to 1 row per zip prefix before join)
 */

-- ===========================
-- Data Sanity Check
-- ===========================
-- Validate row counts across all source tables
-- Check for null, duplicates values and missing prices
select * , count() as total_row
from olist_customers_dataset;
select *, count() as total_row
from olist_order_items_dataset;
select *, count() as total_row
from olist_orders_dataset;
select *, count() as total_row
from olist_products_dataset;
select *, count() as total_row
from product_category_name_translation;
select *, count() as total_rows,
count(case when customer_id is null then 1 end) as customer_id_null,
count(case when customer_unique_id is null then 1 end) as customer_unique_id_null,
count(case when customer_zip_code_prefix is null then 1 end) as customer_zip_code_prefix_null,
count(case when customer_city is null then 1 end) as customer_city_null,
count(case when customer_state is null then 1 end) as customer_state_null
from olist_customers_dataset;
select *, count() as total_rows, 
count(case when order_id is null then 1 end) as order_id_null,
count(case when order_item_id is null then 1 end) as order_item_id_null,
count(case when product_id is null then 1 end) as product_id_null,
count(case when seller_id is null then 1 end) as seller_id_null,
count(case when shipping_limit_date is null then 1 end) as shipping_limit_date_null,
count(case when price is null then 1 end)as price_null,
count(case when freight_value is null then 1 end) as freight_value_null
from olist_order_items_dataset;
select *, count() as total_row,
count(case when order_id is null then 1 end) as order_id_null,
count(case when customer_id is null then 1 end) as customer_id_null,
count(case when order_status is null then 1 end) as order_status_null,
count(case when order_purchase_timestamp is null then 1 end)as order_purchase_timestamp_null,
count(case when order_approved_at is null then 1 end) as order_approved_at_null,
count(case when order_delivered_carrier_date is null then 1 end) as order_delivered_carrier_date_null,
count(case when order_delivered_customer_date is null then 1 end)as order_delivered_customer_date_null,
count(case when order_estimated_delivery_date is null then 1 end)as order_estimated_delivery_date_null
from olist_orders_dataset;
select *, count() as total_row,
count(case when product_id is null then 1 end) as product_id_null,
count(case when product_category_name is null then 1 end) as product_category_name_null,
count(case when product_name_lenght is null then 1 end) as product_name_lenght_null,
count(case when product_description_lenght is null then 1 end ) as product_description_lenght_null,
count(case when product_photos_qty is null then 1 end) as product_photos_qty_null,
count(case when product_weight_g is null then 1 end) as product_weight_g_null,
count(case when product_length_cm is null then 1 end) as product_length_cm,
count(case when product_height_cm is null then 1 end ) as product_height_cm_null,
count(case when product_width_cm is null then 1 end) as product_width_cm_null
from olist_products_dataset;
select *, count() as total_row,
count(case when product_category_name is null then 1 end) as product_category_name_null,
count(case when product_category_name_english is null then 1 end) as product_category_name_null
from product_category_name_translation;

-- Duplicate check
select customer_id, count(*) as row_count
from olist_customers_dataset
group by customer_id
having count(*) > 1;
select customer_unique_id, count(*) as row_count
from olist_customers_dataset
group by customer_unique_id
having count(*) > 1;
select count(*) as duplicate_customer_unique_id
from ( select customer_unique_id from olist_customers_dataset group by customer_unique_id having count(*) > 1);
select order_id, order_item_id, count(*) as total_rows
from olist_order_items_dataset
group by order_id, order_item_id
having count(*) >1 ;
select order_id, count(*) as total_rows
from olist_orders_dataset
group by order_id
having count(*) > 1;
select product_id, count(*) as total_rows
from olist_products_dataset
group by product_id
having count(*) > 1;

-- Relationship Check
SELECT COUNT(*) AS unmatched_orders
FROM olist_orders_dataset o
LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
select count(*) as unmatched_orders
from olist_orders_dataset o
left join olist_order_items_dataset i
on o.order_id = i.order_id
where o.order_id is null;
SELECT COUNT(*) AS unmatched_products
FROM olist_order_items_dataset oi
LEFT JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;
SELECT COUNT(*) AS unmatched_categories
FROM olist_products_dataset p
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NULL;
SELECT DISTINCT p.product_category_name
FROM olist_products_dataset p
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Category name translation
SELECT *
FROM product_category_name_translation
WHERE product_category_name LIKE '%gamer%'
   OR product_category_name LIKE '%portateis%';

-- ===========================
-- Timestamp integrity & negative duration anomaly audit
-- ===========================
-- Identifiying bottleneck  Analysis
-- Hour calculation
SELECT
    order_id,
    ROUND(
        (julianday(order_approved_at) - julianday(order_purchase_timestamp)) * 24,
        2
    ) AS purchase_to_approval_hours,
    ROUND(
        (julianday(order_delivered_carrier_date) - julianday(order_approved_at)) * 24,
        2
    ) AS approval_to_carrier_hours,
    ROUND(
        (julianday(order_delivered_customer_date) - julianday(order_delivered_carrier_date)) * 24,
        2
    ) AS carrier_to_delivery_hours
FROM olist_orders_dataset
WHERE order_purchase_timestamp IS NOT NULL
  AND order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL; 
-- Count of negative records     
SELECT
    SUM(CASE 
        WHEN (julianday(order_approved_at) - julianday(order_purchase_timestamp)) < 0 
        THEN 1 ELSE 0 
    END) AS negative_purchase_to_approval,
    SUM(CASE 
        WHEN (julianday(order_delivered_carrier_date) - julianday(order_approved_at)) < 0 
        THEN 1 ELSE 0 
    END) AS negative_approval_to_carrier,
    SUM(CASE 
        WHEN (julianday(order_delivered_customer_date) - julianday(order_delivered_carrier_date)) < 0 
        THEN 1 ELSE 0 
    END) AS negative_carrier_to_delivery
FROM olist_orders_dataset;   
-- negative records of approval to carrier handoff 
SELECT
    order_id,
    order_approved_at,
    order_delivered_carrier_date,
    ROUND(
        (julianday(order_delivered_carrier_date) -
         julianday(order_approved_at)) * 24,
        2
    ) AS approval_to_carrier_hours
FROM olist_orders_dataset
WHERE julianday(order_delivered_carrier_date)
    < julianday(order_approved_at)   
LIMIT 20;
-- Negative records of carrier handsoff to customer
SELECT
    order_id,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    ROUND(
        (julianday(order_delivered_customer_date) -
         julianday(order_delivered_carrier_date)) * 24,
        2
    ) AS approval_to_carrier_hours
FROM olist_orders_dataset
WHERE julianday(order_delivered_customer_date)
    < julianday(order_delivered_carrier_date)
LIMIT 20;
-- Percent of negavtive records 
SELECT
    COUNT(CASE
        WHEN order_purchase_timestamp IS NOT NULL
         AND order_approved_at IS NOT NULL
        THEN 1
    END) AS purchase_approval_records,
    SUM(CASE
        WHEN order_purchase_timestamp IS NOT NULL
         AND order_approved_at IS NOT NULL
         AND julianday(order_approved_at) < julianday(order_purchase_timestamp)
        THEN 1 ELSE 0
    END) AS negative_purchase_approval,
    ROUND(
        100.0 * SUM(CASE
            WHEN order_purchase_timestamp IS NOT NULL
             AND order_approved_at IS NOT NULL
             AND julianday(order_approved_at) < julianday(order_purchase_timestamp)
            THEN 1 ELSE 0
        END)
        /
        COUNT(CASE
            WHEN order_purchase_timestamp IS NOT NULL
             AND order_approved_at IS NOT NULL
            THEN 1
        END),
        2
    ) AS negative_purchase_approval_pct,
    COUNT(CASE
        WHEN order_approved_at IS NOT NULL
         AND order_delivered_carrier_date IS NOT NULL
        THEN 1
    END) AS approval_carrier_records,
    SUM(CASE
        WHEN order_approved_at IS NOT NULL
         AND order_delivered_carrier_date IS NOT NULL
         AND julianday(order_delivered_carrier_date) < julianday(order_approved_at)
        THEN 1 ELSE 0
    END) AS negative_approval_carrier,
    ROUND(
        100.0 * SUM(CASE
            WHEN order_approved_at IS NOT NULL
             AND order_delivered_carrier_date IS NOT NULL
             AND julianday(order_delivered_carrier_date) < julianday(order_approved_at)
            THEN 1 ELSE 0
        END)
        /
        COUNT(CASE
            WHEN order_approved_at IS NOT NULL
             AND order_delivered_carrier_date IS NOT NULL
            THEN 1
        END),
        2
    ) AS negative_approval_carrier_pct,
    COUNT(CASE
        WHEN order_delivered_carrier_date IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
        THEN 1
    END) AS carrier_delivery_records,
    SUM(CASE
        WHEN order_delivered_carrier_date IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
         AND julianday(order_delivered_customer_date) < julianday(order_delivered_carrier_date)
        THEN 1 ELSE 0
    END) AS negative_carrier_delivery,
    ROUND(
        100.0 * SUM(CASE
            WHEN order_delivered_carrier_date IS NOT NULL
             AND order_delivered_customer_date IS NOT NULL
             AND julianday(order_delivered_customer_date) < julianday(order_delivered_carrier_date)
            THEN 1 ELSE 0
        END)
        /
        COUNT(CASE
            WHEN order_delivered_carrier_date IS NOT NULL
             AND order_delivered_customer_date IS NOT NULL
            THEN 1
        END),
        2
    ) AS negative_carrier_delivery_pct
FROM olist_orders_dataset;

-- Average calculation excluding negavtive records 
SELECT
    ROUND(
        AVG(
            CASE
                WHEN julianday(order_approved_at) >= julianday(order_purchase_timestamp)
                THEN (julianday(order_approved_at) - julianday(order_purchase_timestamp)) * 24
            END
        ), 2
    ) AS avg_purchase_to_approval_hours,
    ROUND(
        AVG(
            CASE
                WHEN julianday(order_delivered_carrier_date) >= julianday(order_approved_at)
                THEN (julianday(order_delivered_carrier_date) - julianday(order_approved_at)) * 24
            END
        ), 2
    ) AS avg_approval_to_carrier_hours,
    ROUND(
        AVG(
            CASE
                WHEN julianday(order_delivered_customer_date) >= julianday(order_delivered_carrier_date)
                THEN (julianday(order_delivered_customer_date) - julianday(order_delivered_carrier_date)) * 24
            END
        ), 2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset;

-- ===========================
-- Product category & baskedt composition
-- ===========================
-- Product Causing delay
-- Identify unique product/category per order
SELECT
    distinct_products,
    distinct_categories,
    COUNT(*) AS order_count
FROM (
    SELECT
        oi.order_id,
        COUNT(DISTINCT oi.product_id) AS distinct_products,
        COUNT(DISTINCT p.product_category_name) AS distinct_categories
    FROM olist_order_items_dataset oi
    LEFT JOIN olist_products_dataset p
        ON oi.product_id = p.product_id
    GROUP BY oi.order_id
)
GROUP BY distinct_products, distinct_categories
ORDER BY distinct_categories, distinct_products;

-- Count of no order items 
SELECT
    COUNT(*) AS orders_without_items
FROM olist_orders_dataset o
LEFT JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;
-- No order item records 
SELECT
    o.order_id
FROM olist_orders_dataset o
LEFT JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;
-- Product category duration of carrier to customer delivery
WITH order_category AS (
    SELECT DISTINCT
        oi.order_id,
        p.product_category_name
    FROM olist_order_items_dataset oi
    LEFT JOIN olist_products_dataset p
        ON oi.product_id = p.product_id
    WHERE p.product_category_name IS NOT NULL
),
single_category_orders AS (
    SELECT
        order_id
    FROM order_category
    GROUP BY order_id
    HAVING COUNT(DISTINCT product_category_name) = 1
),
category_orders AS (
    SELECT
        oc.order_id,
        oc.product_category_name
    FROM order_category oc
    INNER JOIN single_category_orders sco
        ON oc.order_id = sco.order_id
)
SELECT
    COALESCE(t.product_category_name_english, co.product_category_name) AS product_category,
    COUNT(*) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM category_orders co
INNER JOIN olist_orders_dataset o
    ON co.order_id = o.order_id
LEFT JOIN product_category_name_translation t
    ON co.product_category_name = t.product_category_name
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
GROUP BY
    COALESCE(t.product_category_name_english, co.product_category_name)
ORDER BY avg_carrier_to_delivery_hours DESC;

-- ===========================
-- Customer & seller geography analysis
-- ===========================
--- Customer Location Analysis
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset o
INNER JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
GROUP BY c.customer_state
ORDER BY avg_carrier_to_delivery_hours DESC;
-- product category * customer location
SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name
    ) AS product_category,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset o
INNER JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
  AND TRIM(p.product_category_name) <> ''
GROUP BY
    product_category,
    c.customer_state
ORDER BY
    product_category,
    avg_carrier_to_delivery_hours DESC;

--seller level geoloaction analysis
SELECT
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
INNER JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
GROUP BY s.seller_state
ORDER BY avg_carrier_to_delivery_hours DESC;
-- Product category * seller location level performance analysis
SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name
    ) AS product_category,
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
INNER JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
  AND TRIM(p.product_category_name) <> ''
GROUP BY
    product_category,
    s.seller_state
ORDER BY
    product_category,
    avg_carrier_to_delivery_hours DESC;


--- Seller location Vs, Customer location average hour from carrier to customer delivery
SELECT
    s.seller_state,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
INNER JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
INNER JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
GROUP BY
    s.seller_state,
    c.customer_state
ORDER BY
    avg_carrier_to_delivery_hours DESC;
-- product category with seller location vs customer location
SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name
    ) AS product_category,
    s.seller_state,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(
        AVG(
            (julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)) * 24
        ),
        2
    ) AS avg_carrier_to_delivery_hours
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
INNER JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
INNER JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_delivered_carrier_date IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL
  AND julianday(o.order_delivered_customer_date)
      >= julianday(o.order_delivered_carrier_date)
  AND TRIM(p.product_category_name) <> ''
GROUP BY
    product_category,
    s.seller_state,
    c.customer_state
ORDER BY
    avg_carrier_to_delivery_hours DESC;

-- ===========================
-- Geolocation distance band & same state vs. cross state
-- ===========================
-- Geolocation Analysis
-- null check
SELECT COUNT(*) AS sellers_without_coordinates
FROM olist_sellers_dataset s
LEFT JOIN (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS avg_latitude,
        AVG(geolocation_lng) AS avg_longitude
    FROM olist_geolocation_dataset
    GROUP BY geolocation_zip_code_prefix
) g
    ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE g.avg_latitude IS NULL;
-- customer count
SELECT COUNT(*) AS total_customers
FROM olist_customers_dataset;
-- Null check of customer with no cordinates 
SELECT COUNT(*) AS customers_without_coordinates
FROM olist_customers_dataset c
LEFT JOIN (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS avg_latitude,
        AVG(geolocation_lng) AS avg_longitude
    FROM olist_geolocation_dataset
    GROUP BY geolocation_zip_code_prefix
) g
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE g.avg_latitude IS NULL; 
-- Haversine distance
SELECT 
    COUNT(*) AS total_records,
    COUNT(distance_km) AS records_with_distance,
    COUNT(*) - COUNT(distance_km) AS records_without_distance
FROM (
SELECT
    order_id,
    seller_id,
    seller_zip_code_prefix,
    seller_latitude,
    seller_longitude,
    customer_zip_code_prefix,
    customer_latitude,
    customer_longitude,
    carrier_to_customer_hours,
    6371 * 2 * ASIN(
        SQRT(
            POWER(
                SIN(
                    RADIANS(customer_latitude - seller_latitude) / 2
                ),
                2
            )
            +
            COS(RADIANS(seller_latitude))
            * COS(RADIANS(customer_latitude))
            * POWER(
                SIN(
                    RADIANS(customer_longitude - seller_longitude) / 2
                ),
                2
            )
        )
    ) AS distance_km
FROM (
    SELECT DISTINCT
        oi.order_id,
        oi.seller_id,
        s.seller_zip_code_prefix,
        sg.avg_latitude AS seller_latitude,
        sg.avg_longitude AS seller_longitude,
        c.customer_zip_code_prefix,
        cg.avg_latitude AS customer_latitude,
        cg.avg_longitude AS customer_longitude,
        (
            julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)
        ) * 24 AS carrier_to_customer_hours
    FROM olist_order_items_dataset oi
    JOIN olist_orders_dataset o
        ON oi.order_id = o.order_id
    JOIN olist_sellers_dataset s
        ON oi.seller_id = s.seller_id
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) sg
        ON s.seller_zip_code_prefix = sg.geolocation_zip_code_prefix
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) cg
        ON c.customer_zip_code_prefix = cg.geolocation_zip_code_prefix
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_carrier_date IS NOT NULL
      AND o.order_delivered_customer_date IS NOT NULL
      AND sg.avg_latitude IS NOT NULL
      AND cg.avg_latitude IS NOT NULL )
      );
-- Distance Band Aggregation 
SELECT
    CASE
        WHEN distance_km < 100 THEN '0–100 km'
        WHEN distance_km < 300 THEN '100–300 km'
        WHEN distance_km < 500 THEN '300–500 km'
        WHEN distance_km < 1000 THEN '500–1000 km'
        ELSE '1000+ km'
    END AS distance_band,
    COUNT(*) AS orders,
    ROUND(AVG(carrier_to_customer_hours), 2) AS avg_last_mile_hours
FROM (
SELECT
    order_id,
    seller_id,
    seller_zip_code_prefix,
    seller_latitude,
    seller_longitude,
    customer_zip_code_prefix,
    customer_latitude,
    customer_longitude,
    carrier_to_customer_hours,
    6371 * 2 * ASIN(
        SQRT(
            POWER(
                SIN(
                    RADIANS(customer_latitude - seller_latitude) / 2
                ),
                2
            )
            +
            COS(RADIANS(seller_latitude))
            * COS(RADIANS(customer_latitude))
            * POWER(
                SIN(
                    RADIANS(customer_longitude - seller_longitude) / 2
                ),
                2
            )
        )
    ) AS distance_km
FROM (
    SELECT DISTINCT
        oi.order_id,
        oi.seller_id,
        s.seller_zip_code_prefix,
        sg.avg_latitude AS seller_latitude,
        sg.avg_longitude AS seller_longitude,
        c.customer_zip_code_prefix,
        cg.avg_latitude AS customer_latitude,
        cg.avg_longitude AS customer_longitude,
        (
            julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)
        ) * 24 AS carrier_to_customer_hours
    FROM olist_order_items_dataset oi
    JOIN olist_orders_dataset o
        ON oi.order_id = o.order_id
    JOIN olist_sellers_dataset s
        ON oi.seller_id = s.seller_id
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) sg
        ON s.seller_zip_code_prefix = sg.geolocation_zip_code_prefix
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) cg
        ON c.customer_zip_code_prefix = cg.geolocation_zip_code_prefix
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_carrier_date IS NOT NULL
      AND o.order_delivered_customer_date IS NOT NULL
      AND sg.avg_latitude IS NOT NULL
      AND cg.avg_latitude IS NOT NULL )
      )   
GROUP BY distance_band
ORDER BY
    CASE distance_band
        WHEN '0–100 km' THEN 1
        WHEN '100–300 km' THEN 2
        WHEN '300–500 km' THEN 3
        WHEN '500–1000 km' THEN 4
        WHEN '1000+ km' THEN 5
    END;
-- Overall Same-State vs. Cross-State Comparison 
SELECT
    CASE
        WHEN s.seller_state = c.customer_state THEN 'Same State'
        ELSE 'Cross State'
    END AS route_type,
    COUNT(*) AS records,
    ROUND(AVG(d.distance_km), 2) AS avg_distance_km,
    ROUND(AVG(d.carrier_to_customer_hours), 2) AS avg_last_mile_hours
FROM (
    SELECT DISTINCT
        oi.order_id,
        oi.seller_id,
        s.seller_state,
        c.customer_state,
        6371 * 2 * ASIN(
            SQRT(
                POWER(
                    SIN(
                        RADIANS(cg.avg_latitude - sg.avg_latitude) / 2
                    ),
                    2
                )
                +
                COS(RADIANS(sg.avg_latitude))
                * COS(RADIANS(cg.avg_latitude))
                * POWER(
                    SIN(
                        RADIANS(cg.avg_longitude - sg.avg_longitude) / 2
                    ),
                    2
                )
            )
        ) AS distance_km,
        (
            julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)
        ) * 24 AS carrier_to_customer_hours
    FROM olist_order_items_dataset oi
    JOIN olist_orders_dataset o
        ON oi.order_id = o.order_id
    JOIN olist_sellers_dataset s
        ON oi.seller_id = s.seller_id
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) sg
        ON s.seller_zip_code_prefix = sg.geolocation_zip_code_prefix
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) cg
        ON c.customer_zip_code_prefix = cg.geolocation_zip_code_prefix
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_carrier_date IS NOT NULL
      AND o.order_delivered_customer_date IS NOT NULL
      AND sg.avg_latitude IS NOT NULL
      AND cg.avg_latitude IS NOT NULL
) d
JOIN olist_sellers_dataset s
    ON d.seller_id = s.seller_id
JOIN olist_orders_dataset o
   ON d.order_id = o.order_id
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
GROUP BY route_type;
-- Distance Band × Route Type 14
SELECT 
    CASE
        WHEN distance_km < 100 THEN '0–100 km'
        WHEN distance_km < 300 THEN '100–300 km'
        WHEN distance_km < 500 THEN '300–500 km'
        WHEN distance_km < 1000 THEN '500–1,000 km'
        ELSE '1,000+ km'
    END AS distance_band,
    route_type,
    COUNT(*) AS records,
    ROUND(AVG(distance_km), 2) AS avg_distance_km,
    ROUND(AVG(carrier_to_customer_hours), 2) AS avg_last_mile_hours
FROM (
    SELECT DISTINCT
        oi.order_id,
        oi.seller_id,
        CASE
            WHEN s.seller_state = c.customer_state
                THEN 'Same State'
            ELSE 'Cross State'
        END AS route_type,
        6371 * 2 * ASIN(
            SQRT(
                POWER(
                    SIN(
                        RADIANS(cg.avg_latitude - sg.avg_latitude) / 2
                    ),
                    2
                )
                +
                COS(RADIANS(sg.avg_latitude))
                * COS(RADIANS(cg.avg_latitude))
                * POWER(
                    SIN(
                        RADIANS(cg.avg_longitude - sg.avg_longitude) / 2
                    ),
                    2
                )
            )
        ) AS distance_km,
        (
            julianday(o.order_delivered_customer_date)
            - julianday(o.order_delivered_carrier_date)
        ) * 24 AS carrier_to_customer_hours
    FROM olist_order_items_dataset oi
    JOIN olist_orders_dataset o
        ON oi.order_id = o.order_id
    JOIN olist_sellers_dataset s
        ON oi.seller_id = s.seller_id
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) sg
        ON s.seller_zip_code_prefix = sg.geolocation_zip_code_prefix
    LEFT JOIN (
        SELECT
            geolocation_zip_code_prefix,
            AVG(geolocation_lat) AS avg_latitude,
            AVG(geolocation_lng) AS avg_longitude
        FROM olist_geolocation_dataset
        GROUP BY geolocation_zip_code_prefix
    ) cg
        ON c.customer_zip_code_prefix = cg.geolocation_zip_code_prefix
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_carrier_date IS NOT NULL
      AND o.order_delivered_customer_date IS NOT NULL
      AND sg.avg_latitude IS NOT NULL
      AND cg.avg_latitude IS NOT NULL
) x
GROUP BY
    distance_band,
    route_type
ORDER BY
    CASE distance_band
        WHEN '0–100 km' THEN 1
        WHEN '100–300 km' THEN 2
        WHEN '300–500 km' THEN 3
        WHEN '500–1,000 km' THEN 4
        WHEN '1,000+ km' THEN 5
    END,
    route_type;

-- ===========================
-- Secondary bottleneck check & approval to carrier complexity
-- ===========================
-- Approval to Carrier delay
-- Multiple order check 
SELECT
    CASE
        WHEN seller_count = 1 THEN '1 Seller'
        WHEN seller_count = 2 THEN '2 Sellers'
        ELSE '3+ Sellers'
    END AS seller_complexity,
    CASE
        WHEN item_count = 1 THEN '1 Item'
        WHEN item_count BETWEEN 2 AND 3 THEN '2–3 Items'
        ELSE '4+ Items'
    END AS item_complexity,
    COUNT(*) AS orders,
    ROUND(AVG(approval_to_carrier_hours), 2)
        AS avg_approval_to_carrier_hours
FROM (
    SELECT
        o.order_id,
        COUNT(DISTINCT oi.seller_id) AS seller_count,
        COUNT(oi.order_item_id) AS item_count,
        (
            julianday(o.order_delivered_carrier_date)
            - julianday(o.order_approved_at)
        ) * 24 AS approval_to_carrier_hours
    FROM olist_orders_dataset o
    JOIN olist_order_items_dataset oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_approved_at IS NOT NULL
      AND o.order_delivered_carrier_date IS NOT NULL
      AND o.order_delivered_carrier_date >= o.order_approved_at
    GROUP BY o.order_id
) x
GROUP BY
    seller_complexity,
    item_complexity
ORDER BY
    seller_complexity,
    item_complexity;

-- ===========================
-- Final Business Takeways
-- ===========================
-- Carrier-to-Customer (Last Mile) consumes 74.32% (9.33 days / 224.01 hrs) of the total 12.56-day fulfillment cycle, making it the primary bottleneck.
-- Category-level last-mile durations cluster tightly across high-volume categories, ruling out SKU-specific handling as the root driver.
-- High seller concentration in SP (70.8%) combined with cross-state routing friction drives a 5.6x last-mile gap between SP->SP (113.86h) and SP->RR (633.04h).
-- Cross-state shipments experience systematically higher transit times than same-state shipments even within identical Haversine distance bands, justifying a Dual-Funnel Routing architecture (Same-State vs. Cross-State).






