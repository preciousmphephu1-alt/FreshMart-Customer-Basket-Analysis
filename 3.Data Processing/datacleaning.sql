SHOW TABLES IN freshmart.freshmartdataset;

DESCRIBE TABLE freshmart.freshmartdataset.transactions;

-- FRESHMART: TRANSACTIONS DATA QUALITY CHECK
-- Purpose: Check total records and missing values

SELECT
-- Count all transaction records
    COUNT(*) AS total_records,
 -- Check for missing transaction IDs
    SUM(CASE
        WHEN transaction_id IS NULL OR TRIM(transaction_id) = ''
        THEN 1 ELSE 0
    END) AS missing_transaction_id,
-- Check for missing store IDs
    SUM(CASE
        WHEN store_id IS NULL OR TRIM(store_id) = ''
        THEN 1 ELSE 0
    END) AS missing_store_id,

    -- Check for missing transaction dates
    SUM(CASE
        WHEN transaction_date IS NULL OR TRIM(transaction_date) = ''
        THEN 1 ELSE 0
    END) AS missing_transaction_date,

    -- Check for missing customer IDs
    SUM(CASE
        WHEN customer_id IS NULL OR TRIM(customer_id) = ''
        THEN 1 ELSE 0
    END) AS missing_customer_id,

    -- Check for missing item quantities
    SUM(CASE
        WHEN num_items IS NULL
        THEN 1 ELSE 0
    END) AS missing_num_items,

    -- Check for missing basket values
    SUM(CASE
        WHEN basket_value_zar IS NULL
        THEN 1 ELSE 0
    END) AS missing_basket_value

-- Specify the original Transactions table
FROM freshmart.freshmartdataset.transactions;

-- FRESHMART: DUPLICATE TRANSACTION CHECK
-- Purpose: Identify repeated transaction IDs

SELECT
    transaction_id,
    COUNT(*) AS record_count
FROM freshmart.freshmartdataset.transactions
GROUP BY transaction_id
-- Return only transaction IDs appearing more than once
HAVING COUNT(*) > 1
ORDER BY record_count DESC;

-- FRESHMART: INVALID TRANSACTION VALUE CHECK
-- Purpose: Identify unusual item quantities and basket values


SELECT
-- Count transactions with zero items
    SUM(CASE WHEN num_items = 0 THEN 1 ELSE 0 END)
        AS zero_item_transactions,
-- Count transactions with negative item quantities
    SUM(CASE WHEN num_items < 0 THEN 1 ELSE 0 END)
        AS negative_item_transactions,
-- Count transactions with zero basket values
    SUM(CASE WHEN basket_value_zar = 0 THEN 1 ELSE 0 END)
        AS zero_basket_values,
 -- Count transactions with negative basket values
    SUM(CASE WHEN basket_value_zar < 0 THEN 1 ELSE 0 END)
        AS negative_basket_values
FROM freshmart.freshmartdataset.transactions;

-- FRESHMART: TRANSACTION DATE VALIDATION
-- Purpose: Identifying invalid dates and check date range

SELECT
 -- Count dates that cannot be converted
    SUM(
        CASE
            WHEN TRY_CAST(transaction_date AS DATE) IS NULL
            THEN 1 ELSE 0
        END
    ) AS invalid_dates,
-- Find the earliest valid transaction date
    MIN(TRY_CAST(transaction_date AS DATE)) AS earliest_date,
-- Find the latest valid transaction date
    MAX(TRY_CAST(transaction_date AS DATE)) AS latest_date
FROM freshmart.freshmartdataset.transactions;

-- FRESHMART: LOYALTY MEMBERSHIP CONSISTENCY CHECK
-- Purpose: Compare customer IDs with loyalty status

SELECT
-- Show loyalty membership status
    is_loyalty_member,
-- Count transactions in each loyalty group
    COUNT(*) AS total_transactions,
 -- Count transactions with blank customer IDs
    SUM(CASE
            WHEN customer_id IS NULL OR TRIM(customer_id) = ''
            THEN 1 ELSE 0
        END ) AS blank_customer_ids,
-- Count transactions with customer IDs
    SUM(CASE
            WHEN customer_id IS NOT NULL AND TRIM(customer_id) <> ''THEN 1 ELSE 0
        END) AS available_customer_ids
FROM freshmart.freshmartdataset.transactions
GROUP BY is_loyalty_member
ORDER BY is_loyalty_member;


-- FRESHMART: PAYMENT METHOD VALIDATION
-- Purpose: Identifying payment methods and their frequency

SELECT
-- Displaying each payment method
    payment_method,
-- Count transactions for each payment method
    COUNT(*) AS total_transactions
FROM freshmart.freshmartdataset.transactions
GROUP BY payment_method
ORDER BY total_transactions DESC;

-- FRESHMART: DAY-OF-WEEK VALIDATION
-- Purpose: Comparing recorded weekday with actual date

SELECT
    COUNT(*) AS total_records,
-- Count records where the weekday does not match the date
    SUM
    (CASE
            WHEN LOWER(TRIM(day_of_week)) <>
                 LOWER(DATE_FORMAT(TRY_CAST(transaction_date AS DATE), 'EEEE'))THEN 1 ELSE 0
        END) AS mismatched_weekdays
FROM freshmart.freshmartdataset.transactions;

-- FRESHMART: CREATE CLEANED TRANSACTIONS TABLE
-- Purpose: Standardise transaction fields while preserving all original records
 

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.transactions_cleaned
AS

SELECT
-- Transaction identification
    TRIM(transaction_id) AS transaction_id,
-- Store identification
    TRIM(store_id) AS store_id,-- Convert transaction date into proper DATE format
    TRY_CAST(transaction_date AS DATE) AS transaction_date,
-- Standardise weekday text
    INITCAP(TRIM(day_of_week)) AS day_of_week,
-- Preserve blank customer IDs for non-loyalty shoppers
    NULLIF(TRIM(customer_id), '') AS customer_id,
-- Standardise loyalty membership
    INITCAP(TRIM(is_loyalty_member)) AS is_loyalty_member,
-- Item quantity
    num_items,
-- Basket value in South African Rand
    basket_value_zar,
 -- Standardise payment method
    INITCAP(TRIM(payment_method)) AS payment_method
FROM freshmart.freshmartdataset.transactions;

-- Checking whether the cleaned Transactions table exists
SHOW TABLES IN freshmart.freshmartdataset
LIKE 'transactions_cleaned';

-- FRESHMART: VALIDATE CLEANED TRANSACTIONS
-- Purpose: Confirming all records were retained

SELECT
    COUNT(*) AS cleaned_total_records,
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids,
    SUM(
        CASE WHEN transaction_date IS NULL THEN 1 ELSE 0 END
    ) AS invalid_or_missing_dates
FROM freshmart.freshmartdataset.transactions_cleaned;

-- FRESHMART: INSPECT STORES TABLE
-- Purpose: Review columns and data types before cleaning

DESCRIBE TABLE freshmart.freshmartdataset.stores;

-- FRESHMART: STORES DATA QUALITY CHECK
-- Purpose: Identify missing values in important fields

SELECT
    COUNT(*) AS total_stores,

    SUM(CASE WHEN store_id IS NULL OR TRIM(store_id) = ''
        THEN 1 ELSE 0 END) AS missing_store_id,

    SUM(CASE WHEN store_name IS NULL OR TRIM(store_name) = ''
        THEN 1 ELSE 0 END) AS missing_store_name,

    SUM(CASE WHEN province IS NULL OR TRIM(province) = ''
        THEN 1 ELSE 0 END) AS missing_province,

    SUM(CASE WHEN store_format IS NULL OR TRIM(store_format) = ''
        THEN 1 ELSE 0 END) AS missing_store_format,

    SUM(CASE WHEN floor_area_sqm IS NULL
        THEN 1 ELSE 0 END) AS missing_floor_area,

    SUM(CASE WHEN opened_year IS NULL
        THEN 1 ELSE 0 END) AS missing_opened_year,

    SUM(CASE WHEN region_manager IS NULL OR TRIM(region_manager) = ''
        THEN 1 ELSE 0 END) AS missing_region_manager,

    SUM(CASE WHEN has_nearby_competitor IS NULL
        OR TRIM(has_nearby_competitor) = ''
        THEN 1 ELSE 0 END) AS missing_competitor_status,
 SUM(CASE WHEN competitor_open_date IS NULL
        OR TRIM(competitor_open_date) = ''
        THEN 1 ELSE 0 END) AS missing_competitor_date

FROM freshmart.freshmartdataset.stores;

-- Compare competitor status with competitor opening dates

SELECT
    has_nearby_competitor,
    COUNT(*) AS total_stores,
    SUM(
        CASE
            WHEN competitor_open_date IS NULL
                 OR TRIM(competitor_open_date) = ''
            THEN 1 ELSE 0
        END
    ) AS missing_competitor_dates
FROM freshmart.freshmartdataset.stores
GROUP BY has_nearby_competitor
ORDER BY has_nearby_competitor;

-- Checking whether any store IDs are duplicates

SELECT
    store_id,
    COUNT(*) AS occurrences
FROM freshmart.freshmartdataset.stores
GROUP BY store_id
HAVING COUNT(*) > 1;


-- Checking invalid numeric values
SELECT
    COUNT(*) AS total_stores,

    SUM(CASE
        WHEN floor_area_sqm <= 0 THEN 1 ELSE 0
    END) AS invalid_floor_areas,

    MIN(floor_area_sqm) AS smallest_floor_area,
    MAX(floor_area_sqm) AS largest_floor_area,

    SUM(CASE
        WHEN opened_year < 1900
             OR opened_year > 2025
        THEN 1 ELSE 0
    END) AS invalid_opening_years,

    MIN(opened_year) AS earliest_opening_year,
    MAX(opened_year) AS latest_opening_year

FROM freshmart.freshmartdataset.stores;

-- Reviewing the available store categories
--Review province, store format and competitor categories

SELECT
    'Province' AS category,
    province AS category_value,
    COUNT(*) AS total_stores
FROM freshmart.freshmartdataset.stores
GROUP BY province

UNION ALL

SELECT
    'Store Format',
    store_format,
    COUNT(*)
FROM freshmart.freshmartdataset.stores
GROUP BY store_format

UNION ALL

SELECT
    'Nearby Competitor',
    has_nearby_competitor,
    COUNT(*)
FROM freshmart.freshmartdataset.stores
GROUP BY has_nearby_competitor

ORDER BY category, category_value;

-- Creating a cleaned copy of the Stores table

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.stores_cleaned
AS

SELECT
    TRIM(store_id) AS store_id,
    TRIM(store_name) AS store_name,
    INITCAP(TRIM(province)) AS province,
    INITCAP(TRIM(store_format)) AS store_format,
    floor_area_sqm,
    opened_year,
    TRIM(region_manager) AS region_manager,
    INITCAP(TRIM(has_nearby_competitor)) AS has_nearby_competitor,
    TRY_CAST(
        NULLIF(TRIM(competitor_open_date), '') AS DATE
    ) AS competitor_open_date

FROM freshmart.freshmartdataset.stores;

-- Checking whether the cleaned Stores table exists

SHOW TABLES IN freshmart.freshmartdataset
LIKE 'stores_cleaned';

-- FRESHMART CASE STUDY: VALIDATE CLEANED STORES
-- Purpose: Confirming record count and date conversion

SELECT
    COUNT(*) AS cleaned_total_stores,

    COUNT(DISTINCT store_id) AS unique_store_ids,
SUM(
        CASE WHEN competitor_open_date IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_competitor_dates,
SUM(
        CASE WHEN has_nearby_competitor = 'Yes'
             AND competitor_open_date IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_dates_for_competitor_stores

FROM freshmart.freshmartdataset.stores_cleaned;

-- STOCKOUTS DATA INSPECTION
-- Purpose: Review column names and data types

DESCRIBE TABLE freshmart.freshmartdataset.stockouts;

--STOCKOUTS DATA CLEANING
-- Purpose: Inspecting stockout records and identifying missing values

SELECT
    COUNT(*) AS total_stockout_records,

    SUM(CASE WHEN stockout_id IS NULL OR TRIM(stockout_id) = ''
        THEN 1 ELSE 0 END) AS missing_stockout_id,

    SUM(CASE WHEN store_id IS NULL OR TRIM(store_id) = ''
        THEN 1 ELSE 0 END) AS missing_store_id,

    SUM(CASE WHEN date IS NULL OR TRIM(date) = ''
        THEN 1 ELSE 0 END) AS missing_stockout_date,

    SUM(CASE WHEN category IS NULL OR TRIM(category) = ''
        THEN 1 ELSE 0 END) AS missing_category,

    SUM(CASE WHEN duration_hours IS NULL
        THEN 1 ELSE 0 END) AS missing_duration,

    SUM(CASE WHEN note IS NULL OR TRIM(note) = ''
        THEN 1 ELSE 0 END) AS missing_note

FROM freshmart.freshmartdataset.stockouts;


-- FRESHMART CASE STUDY: STOCKOUTS DUPLICATE CHECK
-- Purpose: Identifying duplicate stockout IDs

SELECT
    stockout_id,
    COUNT(*) AS occurrences
FROM freshmart.freshmartdataset.stockouts
GROUP BY stockout_id
HAVING COUNT(*) > 1;

-- STOCKOUT DURATION VALIDATION
-- Purpose: Identifying stockout records with zero, negative and unusually long durations

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN duration_hours = 0
        THEN 1 ELSE 0 END) AS zero_durations,
    SUM(CASE WHEN duration_hours < 0
        THEN 1 ELSE 0 END) AS negative_durations,
    MIN(duration_hours) AS shortest_duration_hours,
    MAX(duration_hours) AS longest_duration_hours,
    AVG(duration_hours) AS average_duration_hours

FROM freshmart.freshmartdataset.stockouts;

--  STOCKOUT DATE VALIDATION
-- Checking stockout date validity and reporting period

SELECT
    COUNT(*) AS total_records,
SUM(
        CASE
            WHEN TRY_CAST(date AS DATE) IS NULL
            THEN 1 ELSE 0
        END
    ) AS invalid_dates,

    MIN(TRY_CAST(date AS DATE)) AS earliest_stockout_date,
    MAX(TRY_CAST(date AS DATE)) AS latest_stockout_date
FROM freshmart.freshmartdataset.stockouts;

-- FRESHMART CASE STUDY: STOCKOUT CATEGORY VALIDATION
-- Purpose: Reviewing product categories affected by stockouts
SELECT
    TRIM(category) AS stockout_category,
    COUNT(*) AS total_stockout_events,
    SUM(duration_hours) AS total_duration_hours,
    AVG(duration_hours) AS average_duration_hours

FROM freshmart.freshmartdataset.stockouts

GROUP BY TRIM(category)
ORDER BY total_stockout_events DESC;

-- STOCKOUT STORE VALIDATION
-- Purpose: Identifying stockout records linked to unknown stores

SELECT
    COUNT(*) AS total_stockout_records,

    COUNT(s.store_id) AS matched_store_records,

    SUM(
        CASE
            WHEN s.store_id IS NULL THEN 1
            ELSE 0
        END
    ) AS unmatched_store_records

FROM freshmart.freshmartdataset.stockouts st

LEFT JOIN freshmart.freshmartdataset.stores_cleaned s
    ON TRIM(st.store_id) = s.store_id;

    -- Creating the cleaned Stockouts table

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.stockouts_cleaned
AS

SELECT
    TRIM(stockout_id) AS stockout_id,
    TRIM(store_id) AS store_id,
    TRY_CAST(date AS DATE) AS stockout_date,
    INITCAP(TRIM(category)) AS category,
    duration_hours,
    TRIM(note) AS note

FROM freshmart.freshmartdataset.stockouts;

-- Checking whether the cleaned Stockouts table exists

SHOW TABLES IN freshmart.freshmartdataset
LIKE 'stockouts_cleaned';

--VALIDATING CLEANED STOCKOUTS
-- Purpose: ConfirmIng if all records and dates were retained

SELECT
    COUNT(*) AS cleaned_total_records,
    COUNT(DISTINCT stockout_id) AS unique_stockout_ids,
SUM( 
        CASE WHEN stockout_date IS NULL
        THEN 1 ELSE 0 END
    ) AS invalid_or_missing_dates,
   SUM(
        CASE WHEN duration_hours <= 0
        THEN 1 ELSE 0 END
    ) AS invalid_durations
FROM freshmart.freshmartdataset.stockouts_cleaned;

-- CLEANED TABLES INVENTORY
-- Purpose:Confirming all three cleaned tables are available

SHOW TABLES IN freshmart.freshmartdataset;

-- TRANSACTIONS-TO-STORES VALIDATION
-- Purpose: Confirming all transactions belong to valid stores
-- Compareing cleaned Transactions with cleaned Stores

SELECT
    COUNT(*) AS total_transactions,

    COUNT(s.store_id) AS matched_store_records,

    SUM(
        CASE
            WHEN s.store_id IS NULL THEN 1
            ELSE 0
        END
    ) AS unmatched_transactions

FROM freshmart.freshmartdataset.transactions_cleaned t

LEFT JOIN freshmart.freshmartdataset.stores_cleaned s
    ON t.store_id = s.store_id;

--  STOCKOUT-TO-STORE VALIDATION
-- Purpose: Identifying stores with and without stockout events
-- Counting stockout events and affected stores

SELECT
    COUNT(*) AS total_stockout_events,

    COUNT(DISTINCT st.store_id) AS stores_with_stockouts,

    COUNT(DISTINCT s.store_id) AS matched_stores,

    SUM(
        CASE
            WHEN s.store_id IS NULL THEN 1
            ELSE 0
        END
    ) AS unmatched_stockout_records

FROM freshmart.freshmartdataset.stockouts_cleaned st

LEFT JOIN freshmart.freshmartdataset.stores_cleaned s
    ON st.store_id = s.store_id;


--  STOCKOUTS BY STORE
-- Purpose: Identifying stores affected by stockout events
-- Summarising stockout events by store

SELECT
    s.store_id,
    s.store_name,
    s.province,
    s.store_format,
    COUNT(st.stockout_id) AS total_stockout_events,
    SUM(st.duration_hours) AS total_stockout_hours

FROM freshmart.freshmartdataset.stores_cleaned s

INNER JOIN freshmart.freshmartdataset.stockouts_cleaned st
    ON s.store_id = st.store_id

GROUP BY
    s.store_id,
    s.store_name,
    s.province,
    s.store_format

ORDER BY total_stockout_events DESC;

-- FRESHMART CASE STUDY: FINAL ANALYSIS PREPARATION
-- Purpose: Confirming transaction dates before joining tables

SELECT
    MIN(transaction_date) AS earliest_transaction_date,
    MAX(transaction_date) AS latest_transaction_date,
    COUNT(*) AS total_transactions
FROM freshmart.freshmartdataset.transactions_cleaned;

--  STOCKOUT DATE ALIGNMENT
-- Purpose: Comparing stockout dates with transaction coverage

SELECT
    MIN(stockout_date) AS earliest_stockout_date,
    MAX(stockout_date) AS latest_stockout_date,
    COUNT(*) AS total_stockout_events,
    COUNT(DISTINCT store_id) AS affected_stores
FROM freshmart.freshmartdataset.stockouts_cleaned
WHERE stockout_date BETWEEN
    DATE '2025-01-01' AND DATE '2025-12-31';

--  DAILY STOCKOUT SUMMARY
-- Purpose: Aggregate stockout events by store and date
-- Summarise stockout activity by store and date

CREATE OR REPLACE TEMP VIEW stockouts_daily_summary AS
SELECT
    store_id,
    stockout_date,
    COUNT(*) AS stockout_events,
    SUM(duration_hours) AS total_stockout_hours,
    COUNT(DISTINCT category) AS affected_categories
FROM freshmart.freshmartdataset.stockouts_cleaned
GROUP BY
    store_id,
    stockout_date;

-- VALIDATE DAILY STOCKOUT SUMMARY
-- Purpose: Checking aggregated stockout events and hours

SELECT
    COUNT(*) AS total_store_stockout_days,
    SUM(stockout_events) AS total_stockout_events,
    SUM(total_stockout_hours) AS total_stockout_hours,
    COUNT(DISTINCT store_id) AS affected_stores
FROM stockouts_daily_summary;

--- FINAL ANALYSIS TABLE
-- Purpose: Combining cleaned transactions, store details and daily stockout summaries for business analysis
--  Preserve all 64,330 transaction records
-- Creating the final joined analysis table

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.freshmart_analysis_table
AS

SELECT
    -- Transaction information
    t.transaction_id,
    t.store_id,
    t.transaction_date,
    t.day_of_week,
    t.customer_id,
    t.is_loyalty_member,
    t.num_items,
    t.basket_value_zar,
    t.payment_method,

    -- Store information
    s.store_name,
    s.province,
    s.store_format,
    s.floor_area_sqm,
    s.opened_year,
    s.region_manager,
    s.has_nearby_competitor,
    s.competitor_open_date,

    -- Daily stockout information
    COALESCE(st.stockout_events, 0) AS stockout_events,
    COALESCE(st.total_stockout_hours, 0) AS stockout_hours,
    COALESCE(st.affected_categories, 0) AS affected_categories

FROM freshmart.freshmartdataset.transactions_cleaned t

LEFT JOIN freshmart.freshmartdataset.stores_cleaned s
    ON t.store_id = s.store_id

LEFT JOIN stockouts_daily_summary st
    ON t.store_id = st.store_id
    AND t.transaction_date = st.stockout_date;

--  FINAL TABLE VERIFICATION
-- Purpose: Confirming the final analysis table

SHOW TABLES IN freshmart.freshmartdataset
LIKE 'freshmart_analysis_table';

-- FRESHMART CASE STUDY: FINAL ANALYSIS TABLE VALIDATION
-- Purpose: Check record counts, unique IDs and missing data

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT transaction_id) AS unique_transactions,

    SUM(
        CASE WHEN store_name IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_store_details,

    SUM(
        CASE WHEN stockout_events IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_stockout_values

FROM freshmart.freshmartdataset.freshmart_analysis_table;

-- FINAL ANALYSIS TABLE STRUCTURE
-- Purpose: Inspect all fields available for analysis

DESCRIBE TABLE
freshmart.freshmartdataset.freshmart_analysis_table;

--  OVERALL BUSINESS PERFORMANCE
-- Purpose: Calculate baseline transaction and basket KPIs
-- Calculate overall FreshMart performance metrics

SELECT
    COUNT(*) AS total_transactions,

    COUNT(DISTINCT store_id) AS total_stores,

    COUNT(DISTINCT customer_id) AS unique_loyalty_customers,

    SUM(num_items) AS total_items_sold,

    ROUND(AVG(num_items), 2) AS average_items_per_basket,

    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,

    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar,

    ROUND(AVG(basket_value_zar / NULLIF(num_items, 0)), 2)
        AS average_value_per_item_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table;

--  MONTHLY BASKET PERFORMANCE
-- Purpose: Analyse monthly transaction and basket trends
-- Calculate monthly basket performance

SELECT
    MONTH(transaction_date) AS month_number,
    DATE_FORMAT(transaction_date, 'MMMM') AS month_name,

    COUNT(*) AS total_transactions,

    SUM(num_items) AS total_items_sold,

    ROUND(AVG(num_items), 2) AS average_items_per_basket,

    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,

    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    MONTH(transaction_date),
    DATE_FORMAT(transaction_date, 'MMMM')
ORDER BY month_number;


-- FIRST HALF VS SECOND HALF COMPARISON
-- Purpose: Comparing basket performance across 2025

SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN 'First Half (Jan-Jun)'
        ELSE 'Second Half (Jul-Dec)'
    END AS year_period,

    COUNT(*) AS total_transactions,

    SUM(num_items) AS total_items_sold,

    ROUND(AVG(num_items), 2) AS average_items_per_basket,

    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,

    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN 'First Half (Jan-Jun)'
        ELSE 'Second Half (Jul-Dec)'
    END

ORDER BY year_period;

-- LOYALTY VS NON-LOYALTY ANALYSIS
-- Purpose: Comparing shopping behaviour by loyalty status

SELECT
    is_loyalty_member,
COUNT(*) AS total_transactions,
COUNT(DISTINCT customer_id) AS unique_customers,
SUM(num_items) AS total_items_sold,
ROUND(AVG(num_items), 2) AS average_items_per_basket,
ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY is_loyalty_member
ORDER BY is_loyalty_member;

-- 
--  BASKET SIZE DISTRIBUTION
-- Purpose: Group transactions by number of items

SELECT
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small Basket (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium Basket (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large Basket (11-20)'
        ELSE 'Very Large Basket (21+)'
    END AS basket_size_category,

COUNT(*) AS total_transactions,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_transactions,
ROUND(AVG(num_items), 2) AS average_items_per_basket,
ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small Basket (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium Basket (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large Basket (11-20)'
        ELSE 'Very Large Basket (21+)'
    END

ORDER BY
    CASE basket_size_category
        WHEN 'Small Basket (1-5)' THEN 1
        WHEN 'Medium Basket (6-10)' THEN 2
        WHEN 'Large Basket (11-20)' THEN 3
        ELSE 4
    END;

-- FRESHMART: STORE FORMAT PERFORMANCE
-- Purpose: Compare basket performance by store format

SELECT
    store_format,
COUNT(*) AS total_transactions,
COUNT(DISTINCT store_id) AS total_stores,
SUM(num_items) AS total_items_sold,
ROUND(AVG(num_items), 2) AS average_items_per_basket,
ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY store_format
ORDER BY average_basket_value_zar DESC;

-- PROVINCE PERFORMANCE ANALYSIS
-- Purpose: Compare basket performance across provinces

SELECT
    province,
COUNT(*) AS total_transactions,
COUNT(DISTINCT store_id) AS total_stores,
SUM(num_items) AS total_items_sold,
ROUND(AVG(num_items), 2) AS average_items_per_basket,
ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY province
ORDER BY average_basket_value_zar DESC;


-- COMPETITOR IMPACT ANALYSIS
-- Purpose: Compare stores with and without competitors

SELECT
    has_nearby_competitor,
COUNT(*) AS total_transactions,
COUNT(DISTINCT store_id) AS total_stores,
SUM(num_items) AS total_items_sold,
ROUND(AVG(num_items), 2) AS average_items_per_basket,
ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY has_nearby_competitor
ORDER BY has_nearby_competitor;

--  STOCKOUT IMPACT ANALYSIS
-- Purpose: Compare basket performance on stockout days

SELECT
    CASE
        WHEN stockout_events > 0 THEN 'Stockout Day'ELSE 'No Recorded Stockout'
    END AS stockout_status,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_stores,
    SUM(num_items) AS total_items_sold,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY
    CASE
        WHEN stockout_events > 0 THEN 'Stockout Day'ELSE 'No Recorded Stockout'
    END
ORDER BY stockout_status;


-- PAYMENT METHOD ANALYSIS
-- Purpose: Comparing basket performance by payment method

SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(num_items) AS total_items_sold,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY payment_method
ORDER BY average_basket_value_zar DESC;


--  DAY-OF-WEEK PERFORMANCE
-- Purpose: Compare basket performance by shopping day

SELECT
    day_of_week,
  COUNT(*) AS total_transactions,
  SUM(num_items) AS total_items_sold,
  ROUND(AVG(num_items), 2) AS average_items_per_basket,
  ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
  ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY day_of_week

ORDER BY
    CASE day_of_week
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
        ELSE 8
    END;


--  COMPETITOR OPENING DATE REVIEW
-- Purpose: Identifying stores with competitor opening dates

SELECT
    store_id,
    store_name,
    province,
    store_format,
    competitor_open_date,
    opened_year

FROM freshmart.freshmartdataset.stores_cleaned
WHERE has_nearby_competitor = 'Yes'
ORDER BY competitor_open_date;


--  BEFORE VS AFTER COMPETITOR OPENING
-- Purpose: Compare basket performance at affected stores

SELECT
    CASE
        WHEN transaction_date < competitor_open_date THEN 'Before Competitor Opening'ELSE 'After Competitor Opening'
    END AS competitor_period,

    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_stores,
    SUM(num_items) AS total_items_sold,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar

FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE has_nearby_competitor = 'Yes'

GROUP BY
    CASE
        WHEN transaction_date < competitor_open_date
            THEN 'Before Competitor Opening'
        ELSE 'After Competitor Opening'
    END

ORDER BY competitor_period;

-- =====================================================
-- FRESHMART: STOCKOUT RATE BY STORE-DAY
-- Purpose: Measure stockout frequency during the
-- recorded stockout observation period
-- =====================================================

WITH stockout_period AS (

    -- Identify the recorded stockout date range
    SELECT
        MIN(stockout_date) AS start_date,
        MAX(stockout_date) AS end_date
    FROM freshmart.freshmartdataset.stockouts_cleaned

),

observed_store_days AS (

    -- Identify unique store-days with transactions
    -- during the stockout observation period
    SELECT DISTINCT
        t.store_id,
        t.transaction_date
    FROM freshmart.freshmartdataset.transactions_cleaned t
    CROSS JOIN stockout_period p
    WHERE t.transaction_date BETWEEN p.start_date AND p.end_date

),

stockout_by_store_day AS (

    -- Aggregate stockout events without duplicating them
    SELECT
        store_id,
        stockout_date AS transaction_date,
        COUNT(*) AS stockout_events,
        SUM(duration_hours) AS total_stockout_hours
    FROM freshmart.freshmartdataset.stockouts_cleaned
    GROUP BY store_id, stockout_date

)

-- Comparing observed store-days with recorded stockout days
SELECT
    COUNT(*) AS total_observed_store_days,
    COUNT(s.store_id) AS store_days_with_stockouts,
    COUNT(*) - COUNT(s.store_id) AS store_days_without_stockouts,
    ROUND(
        COUNT(s.store_id) * 100.0 / COUNT(*),
        2
    ) AS percentage_of_store_days_with_stockouts,
    COALESCE(SUM(s.stockout_events), 0) AS total_stockout_events,
    COALESCE(SUM(s.total_stockout_hours), 0) AS total_stockout_hours

FROM observed_store_days o
LEFT JOIN stockout_by_store_day s
    ON o.store_id = s.store_id
    AND o.transaction_date = s.transaction_date;

-- HYPOTHESIS TEST 1
-- Purpose: Compare average basket value between
-- the first and second halves of 2025

SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period,

    COUNT(*) AS total_transactions,
    ROUND(AVG(basket_value_zar), 2)AS average_basket_value,
    ROUND(STDDEV_SAMP(basket_value_zar), 2)AS standard_deviation,
    ROUND(
        STDDEV_SAMP(basket_value_zar) /
        SQRT(COUNT(*)),
        4
    ) AS standard_error
FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'
        ELSE 'Second Half'
    END

ORDER BY year_period;

-- HYPOTHESIS TEST 2
-- Purpose: Compare average items per basket between
-- the first and second halves of 2025

SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period,

    COUNT(*) AS total_transactions,
    ROUND(AVG(num_items), 2)
        AS average_items_per_basket,
    ROUND(STDDEV_SAMP(num_items), 2)
        AS standard_deviation,
    ROUND(
        STDDEV_SAMP(num_items) / SQRT(COUNT(*)),
        4
    ) AS standard_error

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'
        ELSE 'Second Half'
    END
ORDER BY year_period;


--  HYPOTHESIS TEST 3
-- Purpose: Compare average basket value by
-- loyalty membership status

SELECT
    is_loyalty_member,

    COUNT(*) AS total_transactions,
    ROUND(AVG(basket_value_zar), 2)
        AS average_basket_value,
     ROUND(STDDEV_SAMP(basket_value_zar), 2) AS standard_deviation,
    ROUND(
        STDDEV_SAMP(basket_value_zar) / SQRT(COUNT(*)),
        4
    ) AS standard_error

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY is_loyalty_member
ORDER BY is_loyalty_member;


--  HYPOTHESIS TEST 4
-- Purpose: Compare average basket value by nearby competitor presence

SELECT
    has_nearby_competitor,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_stores,
    ROUND(AVG(basket_value_zar), 2)
        AS average_basket_value,
    ROUND(STDDEV_SAMP(basket_value_zar), 2)
        AS standard_deviation,
    ROUND(
        STDDEV_SAMP(basket_value_zar) / SQRT(COUNT(*)),
        4
    ) AS standard_error
FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY has_nearby_competitor
ORDER BY has_nearby_competitor;


--  STOCKOUT HYPOTHESIS
-- Purpose: Compare average basket value on recorded stockout days and days without recorded stockouts

SELECT
    CASE
        WHEN stockout_events > 0 THEN 'Stockout Day'ELSE 'No Recorded Stockout'
    END AS stockout_status,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_stores,
    ROUND(AVG(basket_value_zar), 2)AS average_basket_value,
    ROUND(AVG(num_items), 2)AS average_items_per_basket,
   ROUND(STDDEV_SAMP(basket_value_zar), 2)AS standard_deviation

FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE MONTH(transaction_date) BETWEEN 9 AND 12
GROUP BY
    CASE
        WHEN stockout_events > 0 THEN 'Stockout Day'ELSE 'No Recorded Stockout'
    END

ORDER BY stockout_status;


-- STORE COVERAGE VALIDATION
-- Purpose: Check transaction coverage by store in the first and second halves of 2025

SELECT
    store_id,
    store_name,

    COUNT(
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 1
        END
    ) AS first_half_transactions,

    COUNT(
        CASE
            WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN 1
        END
    ) AS second_half_transactions
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY
    store_id,
    store_name
ORDER BY store_id;


-- FRESHMART: STORE-LEVEL BASKET VALUE COMPARISON
-- Purpose: Comparing average basket values within each store between the first and second halves

WITH store_period_performance AS (

    SELECT
        store_id,
        store_name,

        -- First-half average basket value
        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN basket_value_zar
            END
        ) AS first_half_average,

        -- Second-half average basket value
        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 7 AND 12
                THEN basket_value_zar
            END
        ) AS second_half_average

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    GROUP BY
        store_id,
        store_name
)

SELECT
    store_id,
    store_name,

    ROUND(first_half_average, 2)
        AS first_half_average_basket,

    ROUND(second_half_average, 2)
        AS second_half_average_basket,

    ROUND(
        second_half_average - first_half_average,
        2
    ) AS basket_value_change,

    ROUND(
        (second_half_average - first_half_average)
        * 100.0 / first_half_average,
        2
    ) AS percentage_change

FROM store_period_performance
ORDER BY percentage_change;


-- SUMMARY OF STORE-LEVEL BASKET CHANGES
-- Purpose: Summarise basket value changes across all 42 stores between the first and second halves

WITH store_performance AS (
   SELECT
        store_id,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN basket_value_zar
            END
        ) AS first_half_average,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN basket_value_zar
            END
        ) AS second_half_average

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    GROUP BY store_id
)

SELECT

    COUNT(*) AS total_stores,

    SUM(
        CASE
            WHEN second_half_average < first_half_average THEN 1 ELSE 0
        END
    ) AS stores_with_declining_baskets,

    SUM(
        CASE
            WHEN second_half_average > first_half_average THEN 1 ELSE 0
        END
    ) AS stores_with_improving_baskets,

    ROUND(
        AVG(
            (second_half_average - first_half_average)
            * 100.0 / first_half_average
        ),
        2
    ) AS average_store_percentage_change,
 ROUND(
        AVG(second_half_average - first_half_average),
        2
    ) AS average_store_basket_value_change
FROM store_performance;


-- FRESHMART: PAIRED STORE-LEVEL HYPOTHESIS TEST
-- Purpose: Testing to see whether average basket value declined across the same stores between both halves of 2025


WITH store_periods AS (

    -- Calculate average basket value for each store
    -- separately in the first and second halves
    SELECT
        store_id,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 1 AND 6
                THEN basket_value_zar
            END
        ) AS first_half_average,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 7 AND 12
                THEN basket_value_zar
            END
        ) AS second_half_average

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    GROUP BY store_id
),

store_differences AS (

    -- Calculate the change for each individual store
    SELECT
        store_id,
        second_half_average - first_half_average
            AS basket_value_difference

    FROM store_periods
)

-- Summarise the paired differences across stores
SELECT
    COUNT(*) AS stores_tested,
       ROUND(AVG(basket_value_difference), 2)AS average_difference,
        ROUND(STDDEV_SAMP(basket_value_difference), 2)AS standard_deviation_of_differences,
        ROUND(AVG(basket_value_difference) /(STDDEV_SAMP(basket_value_difference) / SQRT(COUNT(*))),
        4
    ) AS paired_t_statistic

FROM store_differences;

-- FRESHMART: COMPETITOR OPENING PERIOD VALIDATION
-- Purpose: Check transaction coverage before and after competitor opening dates for affected stores

SELECT
    store_id,
    store_name,
    competitor_open_date,

    COUNT(
        CASE
            WHEN transaction_date < competitor_open_date THEN 1
        END
    ) AS transactions_before_opening,

    COUNT(
        CASE
            WHEN transaction_date >= competitor_open_date THEN 1
        END
    ) AS transactions_after_opening

FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE has_nearby_competitor = 'Yes'
GROUP BY
    store_id,
    store_name,
    competitor_open_date
ORDER BY store_id;


-- COMPETITOR BEFORE-AND-AFTER ANALYSIS
-- Purpose: Compare average basket value within each competitor-affected store before and after opening

SELECT
    store_id,
    store_name,
    competitor_open_date,

    -- Average basket value before competitor opening
    ROUND(
        AVG(
            CASE WHEN transaction_date < competitor_open_date THEN basket_value_zar
            END
        ),
        2
    ) AS average_basket_before,

    -- Average basket value after competitor opening
    ROUND(
        AVG(
            CASE WHEN transaction_date >= competitor_open_date THEN basket_value_zar
            END
        ),
        2
    ) AS average_basket_after,

    -- Difference in average basket value
    ROUND(
        AVG(
            CASE WHEN transaction_date >= competitor_open_date THEN basket_value_zar
            END
        )
        -
        AVG(
            CASE WHEN transaction_date < competitor_open_date THEN basket_value_zar
            END
        ),
        2
    ) AS basket_value_change

FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE has_nearby_competitor = 'Yes'
GROUP BY
    store_id,
    store_name,
    competitor_open_date
ORDER BY store_id;


-- FRESHMART: DIFFERENCE-IN-DIFFERENCES PREPARATION
-- Purpose: Validate store coverage in treatment and control groups across both halves of 2025

SELECT
    has_nearby_competitor AS competitor_group,

    COUNT(DISTINCT store_id) AS total_stores,

    COUNT(DISTINCT
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN store_id
        END
    ) AS stores_with_first_half_transactions,

    COUNT(DISTINCT
        CASE WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN store_id
        END
    ) AS stores_with_second_half_transactions

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY has_nearby_competitor
ORDER BY has_nearby_competitor;


-- FRESHMART: DIFFERENCE-IN-DIFFERENCES ANALYSIS
-- Step 2: Calculate average basket value for the treatment and control groups in both periods

SELECT
    CASE
        WHEN has_nearby_competitor = 'Yes' THEN 'Treatment - Competitor' ELSE 'Control - No Competitor'
    END AS competitor_group,

    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'ELSE 'Second Half'
    END AS year_period,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_stores,
    ROUND(AVG(basket_value_zar), 2)AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY
    CASE
        WHEN has_nearby_competitor = 'Yes' THEN 'Treatment - Competitor'ELSE 'Control - No Competitor'
    END,
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half' ELSE 'Second Half'
    END
ORDER BY
    competitor_group,
    year_period;

-- FRESHMART: DIFFERENCE-IN-DIFFERENCES ANALYSIS
-- Step 3: Comparing average basket value per store


WITH store_performance AS (
    SELECT
        store_id,
        has_nearby_competitor,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN basket_value_zar
            END
        ) AS first_half_average,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN basket_value_zar
            END
        ) AS second_half_average

    FROM freshmart.freshmartdataset.freshmart_analysis_table
    GROUP BY
        store_id,
        has_nearby_competitor
)

SELECT
    CASE
        WHEN has_nearby_competitor = 'Yes'  THEN 'Treatment - Competitor' ELSE 'Control - No Competitor'
    END AS competitor_group,

    COUNT(*) AS total_stores,
    ROUND(AVG(first_half_average), 2)  AS average_first_half,
    ROUND(AVG(second_half_average), 2) AS average_second_half,
    ROUND(AVG(second_half_average - first_half_average), 2) AS average_store_change,
    ROUND( STDDEV_SAMP(second_half_average - first_half_average), 2) AS standard_deviation_of_change

FROM store_performance
GROUP BY has_nearby_competitor
ORDER BY competitor_group;


--  MONTHLY COMPETITOR GROUP COMPARISON
-- Purpose: Compare monthly average basket values between treatment and control stores

SELECT
    MONTH(transaction_date) AS month_number,
    DATE_FORMAT(transaction_date, 'MMMM') AS month_name,

    CASE
        WHEN has_nearby_competitor = 'Yes'THEN 'Treatment - Competitor'ELSE 'Control - No Competitor'
    END AS competitor_group,

    COUNT(*) AS total_transactions,
    ROUND(AVG(basket_value_zar), 2)AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY
    MONTH(transaction_date),
    DATE_FORMAT(transaction_date, 'MMMM'),
    CASE
        WHEN has_nearby_competitor = 'Yes' THEN 'Treatment - Competitor'ELSE 'Control - No Competitor'
    END

ORDER BY
    month_number,
    competitor_group;


-- BASKET VALUE AROUND COMPETITOR OPENING
-- Purpose: Tracking basket value by months before/after each treatment store's competitor opening date

WITH store_monthly_performance AS (

    SELECT
        store_id,
        store_name,
        competitor_open_date,

        12 * (
            YEAR(transaction_date) -
            YEAR(competitor_open_date)
        )
        +
        MONTH(transaction_date) -
        MONTH(competitor_open_date)AS months_from_competitor_opening,
        ROUND(AVG(basket_value_zar), 2) AS average_basket_value

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    WHERE has_nearby_competitor = 'Yes'
      AND competitor_open_date IS NOT NULL

    GROUP BY
        store_id,
        store_name,
        competitor_open_date,
        12 * (
            YEAR(transaction_date) -
            YEAR(competitor_open_date)
        )
        +
        MONTH(transaction_date) -
        MONTH(competitor_open_date)
)

SELECT
    months_from_competitor_opening,
    COUNT(DISTINCT store_id) AS stores_observed,
    ROUND(AVG(average_basket_value), 2)AS average_store_basket_value

FROM store_monthly_performance
GROUP BY months_from_competitor_opening
ORDER BY months_from_competitor_opening;


--  ONE-MONTH BEFORE VS AFTER COMPARISON
-- Compare each treatment store using the month immediately before and after competitor opening

WITH store_monthly_performance AS (
    SELECT
        store_id,
        store_name,

        12 * (
            YEAR(transaction_date) -
            YEAR(competitor_open_date)
        )
        +
        MONTH(transaction_date) -
        MONTH(competitor_open_date)
        AS months_from_opening,

        AVG(basket_value_zar) AS average_basket_value

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    WHERE has_nearby_competitor = 'Yes'
      AND competitor_open_date IS NOT NULL

    GROUP BY
        store_id,
        store_name,
        12 * (
            YEAR(transaction_date) -
            YEAR(competitor_open_date)
        )
        +
        MONTH(transaction_date) -
        MONTH(competitor_open_date)
),

store_comparison AS (

    SELECT
        store_id,
        store_name,

        MAX(
            CASE
                WHEN months_from_opening = -1
                THEN average_basket_value
            END
        ) AS basket_before_opening,

        MAX(
            CASE
                WHEN months_from_opening = 1
                THEN average_basket_value
            END
        ) AS basket_after_opening

    FROM store_monthly_performance

    WHERE months_from_opening IN (-1, 1)

    GROUP BY
        store_id,
        store_name
)

SELECT
    store_id,
    store_name,
    ROUND(basket_before_opening, 2)AS basket_before_opening,
    ROUND(basket_after_opening, 2)AS basket_after_opening,
    ROUND(basket_after_opening - basket_before_opening,
        2
    ) AS basket_value_change

FROM store_comparison
WHERE basket_before_opening IS NOT NULL AND basket_after_opening IS NOT NULL

ORDER BY store_id;



--  SUMMARY OF PAIRED COMPETITOR COMPARISON
-- Purpose: Summarise before-and-after store changes

WITH store_monthly_performance AS (
    SELECT
        store_id,

        12 * (
            YEAR(transaction_date) -
            YEAR(competitor_open_date)
        )
        +
        MONTH(transaction_date) -
        MONTH(competitor_open_date)
        AS months_from_opening,

        AVG(basket_value_zar) AS average_basket_value

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    WHERE has_nearby_competitor = 'Yes'
      AND competitor_open_date IS NOT NULL

    GROUP BY
        store_id,
        12 * (
            YEAR(transaction_date) -
            YEAR(competitor_open_date)
        )
        +
        MONTH(transaction_date) -
        MONTH(competitor_open_date)
),

store_changes AS (

    SELECT
        store_id,
     MAX(CASE
            WHEN months_from_opening = -1 THEN average_basket_value
        END) AS before_opening,

        MAX(CASE
            WHEN months_from_opening = 1 THEN average_basket_value
        END) AS after_opening
    FROM store_monthly_performance
    WHERE months_from_opening IN (-1, 1)
    GROUP BY store_id
)

SELECT
    COUNT(*) AS stores_compared,
    ROUND(AVG(before_opening), 2)   AS average_before_opening,
    ROUND(AVG(after_opening), 2)   AS average_after_opening,
    ROUND(AVG(after_opening - before_opening), 2)  AS average_basket_change,
    ROUND(STDDEV_SAMP(after_opening - before_opening), 2)  AS standard_deviation_of_change

FROM store_changes

WHERE before_opening IS NOT NULL
  AND after_opening IS NOT NULL;


-- DIFFERENCE-IN-DIFFERENCES ANALYSIS
-- Step 3: Comparing average basket value per store

WITH store_performance AS (
    SELECT
        store_id,
        has_nearby_competitor,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN basket_value_zar
            END
        ) AS first_half_average,

        AVG(
            CASE
                WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN basket_value_zar
            END
        ) AS second_half_average

    FROM freshmart.freshmartdataset.freshmart_analysis_table
    GROUP BY
        store_id,
        has_nearby_competitor
)
SELECT
    CASE
        WHEN has_nearby_competitor = 'Yes'THEN 'Treatment - Competitor'ELSE 'Control - No Competitor'
    END AS competitor_group,

    COUNT(*) AS total_stores,
    ROUND(AVG(first_half_average), 2)AS average_first_half,
    ROUND(AVG(second_half_average), 2) AS average_second_half,
    ROUND( AVG(second_half_average - first_half_average), 2) AS average_store_change,
    ROUND( STDDEV_SAMP(second_half_average - first_half_average), 2 ) AS standard_deviation_of_change

FROM store_performance
GROUP BY has_nearby_competitor
ORDER BY competitor_group;


-- FRESHMART: COMPETITOR OPENING ANALYSIS
-- Step 1: Monthly basket performance in treatment stores

SELECT
    store_id,
    store_name,
    competitor_open_date,

    YEAR(transaction_date) AS transaction_year,
    MONTH(transaction_date) AS month_number,
    DATE_FORMAT(transaction_date, 'MMMM') AS month_name,
    COUNT(*) AS total_transactions,
    ROUND(AVG(basket_value_zar), 2)AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

WHERE has_nearby_competitor = 'Yes'

GROUP BY
    store_id,
    store_name,
    competitor_open_date,
    YEAR(transaction_date),
    MONTH(transaction_date),
    DATE_FORMAT(transaction_date, 'MMMM')

ORDER BY
    store_id,
    transaction_year,
    month_number;


-- FRESHMART: COMPETITOR OPENING ANALYSIS
-- Step 2: Comparing 60 days before and after opening

SELECT
    store_id,
    store_name,
    competitor_open_date,

    CASE
        WHEN transaction_date >= DATE_ADD(competitor_open_date, -60)AND transaction_date < competitor_open_date THEN 'Before Opening'
        WHEN transaction_date >= competitor_open_date AND transaction_date < DATE_ADD(competitor_open_date, 60) THEN 'After Opening'
    END AS opening_period,

COUNT(*) AS total_transactions,
ROUND(AVG(basket_value_zar), 2) AS average_basket_value,
ROUND(AVG(num_items), 2) AS average_items_per_basket

FROM freshmart.freshmartdataset.freshmart_analysis_table

WHERE has_nearby_competitor = 'Yes'AND transaction_date >= DATE_ADD(competitor_open_date, -60)
AND transaction_date < DATE_ADD(competitor_open_date, 60)

GROUP BY
    store_id,
    store_name,
    competitor_open_date,

    CASE
        WHEN transaction_date >= DATE_ADD(competitor_open_date, -60)AND transaction_date < competitor_open_date THEN 'Before Opening'
        WHEN transaction_date >= competitor_open_date AND transaction_date < DATE_ADD(competitor_open_date, 60)THEN 'After Opening'
    END

ORDER BY
    store_id,
    opening_period;


-- FRESHMART: CONTROL GROUP COMPARISON
-- Step 1: Compare control stores over the same calendar windows as competitor openings

WITH competitor_dates AS (

    SELECT DISTINCT
        competitor_open_date
    FROM freshmart.freshmartdataset.stores_cleaned
    WHERE has_nearby_competitor = 'Yes'

),

control_performance AS (

    SELECT
        d.competitor_open_date,

        CASE
            WHEN t.transaction_date >=
                 DATE_ADD(d.competitor_open_date, -60)
             AND t.transaction_date < d.competitor_open_date
                THEN 'Before Opening'

            WHEN t.transaction_date >= d.competitor_open_date
             AND t.transaction_date <
                 DATE_ADD(d.competitor_open_date, 60)
                THEN 'After Opening'
        END AS opening_period,

        t.store_id,
        t.basket_value_zar,
        t.num_items

    FROM competitor_dates d
    CROSS JOIN
        freshmart.freshmartdataset.freshmart_analysis_table t
    WHERE t.has_nearby_competitor = 'No'
      AND t.transaction_date >=
          DATE_ADD(d.competitor_open_date, -60)
      AND t.transaction_date <
          DATE_ADD(d.competitor_open_date, 60)
)

SELECT
    opening_period,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_control_stores,
    ROUND(AVG(basket_value_zar), 2)AS average_basket_value,
    ROUND(AVG(num_items), 2)AS average_items_per_basket
FROM control_performance
GROUP BY opening_period
ORDER BY opening_period;


-- CONTROL GROUP EVENT-WINDOW ANALYSIS
-- Step 2: Comparing control stores by competitor opening date
-- Purpose: Check basket performance before and after each of the five competitor opening dates

WITH competitor_dates AS (

    SELECT DISTINCT
        competitor_open_date
    FROM freshmart.freshmartdataset.stores_cleaned
    WHERE has_nearby_competitor = 'Yes'

),

control_performance AS (

    SELECT
        d.competitor_open_date,
        t.store_id,

        CASE
            WHEN t.transaction_date < d.competitor_open_date THEN 'Before Opening'ELSE 'After Opening'
        END AS opening_period,

        t.basket_value_zar,
        t.num_items

    FROM competitor_dates d

    CROSS JOIN
        freshmart.freshmartdataset.freshmart_analysis_table t

    WHERE t.has_nearby_competitor = 'No'
      AND t.transaction_date >=
          DATE_ADD(d.competitor_open_date, -60)
      AND t.transaction_date <
          DATE_ADD(d.competitor_open_date, 60)
)

SELECT
    competitor_open_date,
    opening_period,

    COUNT(*) AS total_transactions,
    COUNT(DISTINCT store_id) AS total_control_stores,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value,
    ROUND(AVG(num_items), 2) AS average_items_per_basket
FROM control_performance
GROUP BY
    competitor_open_date,
    opening_period
ORDER BY
    competitor_open_date,
    opening_period;



--  HYPOTHESIS VALIDATION
-- Step 1: Compare basket-size distribution by period

WITH basket_categories AS (
    SELECT
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half' ELSE 'Second Half'
        END AS year_period,

        CASE
            WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
            WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
            WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)' ELSE 'Very Large (21+)'
        END AS basket_size,

        transaction_id

    FROM freshmart.freshmartdataset.freshmart_analysis_table
)

SELECT
    year_period,
    basket_size,
    COUNT(*) AS total_transactions,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY year_period),
        2
    ) AS percentage_of_transactions

FROM basket_categories

GROUP BY
    year_period,
    basket_size

ORDER BY
    year_period,
    basket_size;

