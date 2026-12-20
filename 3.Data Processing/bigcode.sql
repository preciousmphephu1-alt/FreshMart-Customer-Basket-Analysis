---Big code 


-- Business question:
-- Why is FreshMart's average customer basket getting smaller?
--
-- Purpose:
-- 1. Inspect the original datasets.
-- 2. Clean and validate the data.
-- 3. Create the final analysis table.
-- 4. Analyse customer basket behaviour.
-- 5. Investigate possible business drivers.
--
-- IMPORTANT:
-- Original source tables are preserved.
-- Flagged records are not deleted.

-- SECTION 1: VERIFY SOURCE TABLES
SHOW TABLES IN freshmart.freshmartdataset;

-- SECTION 2: INSPECT ORIGINAL TABLE STRUCTURES

DESCRIBE TABLE freshmart.freshmartdataset.transactions;
DESCRIBE TABLE freshmart.freshmartdataset.stores;
DESCRIBE TABLE freshmart.freshmartdataset.stockouts;
--- INSPECTING ORIGINAL TABLE STRUCTURES

DESCRIBE TABLE freshmart.freshmartdataset.transactions;
DESCRIBE TABLE freshmart.freshmartdataset.stores;


-- SECTION 3: INITIAL DATA QUALITY CHECKS – TRANSACTIONS
-- Purpose: Identifying the missing values in the original dataset.

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN transaction_id IS NULL OR TRIM(transaction_id) = '' THEN 1 ELSE 0 END) AS missing_transaction_id,
    SUM(CASE WHEN store_id IS NULL OR TRIM(store_id) = '' THEN 1 ELSE 0 END) AS missing_store_id,
    SUM(CASE WHEN transaction_date IS NULL OR TRIM(transaction_date) = '' THEN 1 ELSE 0 END) AS missing_transaction_date,
    SUM(CASE WHEN customer_id IS NULL OR TRIM(customer_id) = '' THEN 1 ELSE 0 END) AS missing_customer_id,
    SUM(CASE WHEN num_items IS NULL THEN 1 ELSE 0 END) AS missing_num_items,
    SUM(CASE WHEN basket_value_zar IS NULL THEN 1 ELSE 0 END) AS missing_basket_value

FROM freshmart.freshmartdataset.transactions;


-- CHECKING FOR DUPLICATE TRANSACTION IDs

SELECT
    transaction_id,
    COUNT(*) AS duplicate_count
FROM freshmart.freshmartdataset.transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;


-- CHECKING TO SEE IF THERE INVALID ITEM COUNTS AND BASKET VALUES

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN num_items <= 0 THEN 1 ELSE 0 END) AS invalid_item_counts,
    SUM(CASE WHEN basket_value_zar <= 0 THEN 1 ELSE 0 END) AS invalid_basket_values

FROM freshmart.freshmartdataset.transactions;

-- CHECK TRANSACTION DATE VALIDITY

SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN TRY_CAST(transaction_date AS DATE) IS NULL THEN 1 ELSE 0
        END
    ) AS invalid_dates,
    MIN(TRY_CAST(transaction_date AS DATE)) AS earliest_date,
    MAX(TRY_CAST(transaction_date AS DATE)) AS latest_date

FROM freshmart.freshmartdataset.transactions;


-- CHECK LOYALTY MEMBERSHIP AND CUSTOMER ID CONSISTENCY

SELECT
    is_loyalty_member,
    COUNT(*) AS total_transactions,
    SUM(
        CASE
            WHEN customer_id IS NULL OR TRIM(customer_id) = ''THEN 1 ELSE 0
        END
    ) AS blank_customer_ids,

    SUM(
        CASE
            WHEN customer_id IS NOT NULL AND TRIM(customer_id) <> '' THEN 1 ELSE 0
        END
    ) AS available_customer_ids
FROM freshmart.freshmartdataset.transactions

GROUP BY is_loyalty_member
ORDER BY is_loyalty_member;



-- CHECKING PAYMENT METHOD DISTRIBUTION

SELECT
    payment_method,
    COUNT(*) AS total_transactions

FROM freshmart.freshmartdataset.transactions

GROUP BY payment_method
ORDER BY total_transactions DESC;


-- CHECK DAY-OF-WEEK CONSISTENCY

SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN UPPER(TRIM(day_of_week)) <> UPPER(DATE_FORMAT(TRY_CAST(transaction_date AS DATE), 'EEEE'))THEN 1 ELSE 0
        END
    ) AS mismatched_weekdays

FROM freshmart.freshmartdataset.transactions;



-- CHECKING FOR MISSING VALUES IN THE STORES DATASET

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN store_id IS NULL OR TRIM(store_id) = '' THEN 1 ELSE 0 END) AS missing_store_id,
    SUM(CASE WHEN store_name IS NULL OR TRIM(store_name) = '' THEN 1 ELSE 0 END) AS missing_store_name,
    SUM(CASE WHEN province IS NULL OR TRIM(province) = '' THEN 1 ELSE 0 END) AS missing_province,
    SUM(CASE WHEN store_format IS NULL OR TRIM(store_format) = '' THEN 1 ELSE 0 END) AS missing_store_format,
    SUM(CASE WHEN floor_area_sqm IS NULL THEN 1 ELSE 0 END) AS missing_floor_area,
    SUM(CASE WHEN opened_year IS NULL THEN 1 ELSE 0 END) AS missing_opened_year,
    SUM(CASE WHEN region_manager IS NULL OR TRIM(region_manager) = '' THEN 1 ELSE 0 END) AS missing_region_manager,
    SUM(CASE WHEN has_nearby_competitor IS NULL OR TRIM(has_nearby_competitor) = '' THEN 1 ELSE 0 END) AS missing_competitor_status,
    SUM(CASE WHEN competitor_open_date IS NULL OR TRIM(competitor_open_date) = '' THEN 1 ELSE 0 END) AS missing_competitor_open_date

FROM freshmart.freshmartdataset.stores;


-- CHECKING FOR DUPLICATE STORE IDs

SELECT
    store_id,
    COUNT(*) AS duplicate_count
FROM freshmart.freshmartdataset.stores
GROUP BY store_id
HAVING COUNT(*) > 1;


-- CHECKING FOR INVALID FLOOR AREAS AND OPENING YEARS

SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE WHEN floor_area_sqm <= 0 THEN 1 ELSE 0 END
    ) AS invalid_floor_areas,

    SUM(
        CASE WHEN opened_year < 1900 OR opened_year > YEAR(CURRENT_DATE())THEN 1 ELSE 0 END
    ) AS invalid_opening_years,

    MIN(floor_area_sqm) AS minimum_floor_area,
    MAX(floor_area_sqm) AS maximum_floor_area,
    MIN(opened_year) AS earliest_opening_year,
    MAX(opened_year) AS latest_opening_year

FROM freshmart.freshmartdataset.stores;


-- CHECKING FOR COMPETITOR STATUS AND OPENING DATE CONSISTENCY

SELECT
    has_nearby_competitor,
    COUNT(*) AS total_stores,
    SUM(
        CASE
            WHEN competitor_open_date IS NULL OR TRIM(competitor_open_date) = ''THEN 1 ELSE 0
        END
    ) AS missing_competitor_dates,

    SUM(
        CASE
            WHEN competitor_open_date IS NOT NULL AND TRIM(competitor_open_date) <> ''THEN 1 ELSE 0
        END
    ) AS available_competitor_dates

FROM freshmart.freshmartdataset.stores
GROUP BY has_nearby_competitor
ORDER BY has_nearby_competitor;




-- INITIAL DATA QUALITY CHECKS – STOCKOUTS
-- Purpose: Identifying missing values in the original stockouts dataset.


SELECT
    COUNT(*) AS total_records, -- Counts all stockout records.
    SUM(CASE WHEN stockout_id IS NULL OR TRIM(stockout_id) = '' THEN 1 ELSE 0 END) AS missing_stockout_id, -- Checks for missing stockout IDs.
    SUM(CASE WHEN store_id IS NULL OR TRIM(store_id) = '' THEN 1 ELSE 0 END) AS missing_store_id, -- Checks for missing store IDs.
    SUM(CASE WHEN date IS NULL OR TRIM(date) = '' THEN 1 ELSE 0 END) AS missing_stockout_date, -- Checks for missing stockout dates.
    SUM(CASE WHEN category IS NULL OR TRIM(category) = '' THEN 1 ELSE 0 END) AS missing_category, -- Checks for missing stockout categories.
    SUM(CASE WHEN duration_hours IS NULL THEN 1 ELSE 0 END) AS missing_duration, -- Checks for missing stockout durations.
    SUM(CASE WHEN note IS NULL OR TRIM(note) = '' THEN 1 ELSE 0 END) AS missing_note -- Checks for missing stockout notes.

FROM freshmart.freshmartdataset.stockouts; -- Uses the original stockouts table.



-- CHECKING FOR DUPLICATE STOCKOUT IDs
-- Purpose: Ensure each stockout event has a unique identifier.

SELECT
    stockout_id,
    COUNT(*) AS duplicate_count -- Counts occurrences of each stockout ID.

FROM freshmart.freshmartdataset.stockouts -- Uses the original stockouts table.
GROUP BY stockout_id -- Groups records by stockout ID.
HAVING COUNT(*) > 1; -- Returns IDs that appear more than once.



-- CHECKING FOR INVALID STOCKOUT DURATIONS
-- Purpose: Identifying zero or negative stockout durations.

SELECT
    COUNT(*) AS total_records, -- Counts all stockout records.
    SUM(
        CASE
            WHEN duration_hours <= 0 THEN 1 ELSE 0
        END
    ) AS invalid_durations, -- Counts zero or negative durations.
    MIN(duration_hours) AS minimum_duration, -- Finds the shortest stockout duration.
    MAX(duration_hours) AS maximum_duration, -- Finds the longest stockout duration.
    ROUND(AVG(duration_hours), 2) AS average_duration -- Calculates the average stockout duration.
FROM freshmart.freshmartdataset.stockouts; -- Uses the original stockouts table.


-- CHECK STOCKOUT DATE VALIDITY
-- Purpose: Identify invalid dates and establish the observation period.

SELECT
    COUNT(*) AS total_records, -- Counts all stockout records.

    SUM(
        CASE
            WHEN TRY_CAST(date AS DATE) IS NULL THEN 1
            ELSE 0
        END
    ) AS invalid_dates, -- Counts dates that cannot be converted.

    MIN(TRY_CAST(date AS DATE)) AS earliest_date, -- Finds the first stockout date.

    MAX(TRY_CAST(date AS DATE)) AS latest_date -- Finds the last stockout date.

FROM freshmart.freshmartdataset.stockouts; -- Uses the original stockouts table.

-- CHECKING FOR STOCKOUT DATE VALIDITY
-- Purpose: Identify invalid dates and establish the observation period.

SELECT
    COUNT(*) AS total_records, -- Counts all stockout records.
    SUM(
        CASE
            WHEN TRY_CAST(date AS DATE) IS NULL THEN 1 ELSE 0
        END
    ) AS invalid_dates, -- Counts dates that cannot be converted.
    MIN(TRY_CAST(date AS DATE)) AS earliest_date, -- Finds the first stockout date.
    MAX(TRY_CAST(date AS DATE)) AS latest_date -- Finds the last stockout date.
FROM freshmart.freshmartdataset.stockouts; -- Uses the original stockouts table.


-- CHECKING STOCKOUT CATEGORY DISTRIBUTION
-- Purpose: Identifying the categories affected by stockouts.

SELECT
    category, -- Displays the stockout category.
    COUNT(*) AS total_stockout_events, -- Counts events in each category.
    SUM(duration_hours) AS total_stockout_hours, -- Calculates total hours lost.
    ROUND(AVG(duration_hours), 2) AS average_duration_hours -- Calculates average event duration.
FROM freshmart.freshmartdataset.stockouts
GROUP BY category -- Groups events by category.
ORDER BY total_stockout_events DESC; -- Displays the most frequent category first.


-- CHECK STOCKOUT STORE ID MATCHING
-- Purpose: Identifying stockout records linked to unknown stores.

SELECT
    COUNT(*) AS total_stockout_records, -- Counts all stockout records.
    SUM(
        CASE
            WHEN s.store_id IS NULL THEN 1 ELSE 0
        END
    ) AS unmatched_store_records -- Counts stockouts without a matching store.

FROM freshmart.freshmartdataset.stockouts o
LEFT JOIN freshmart.freshmartdataset.stores s
    ON o.store_id = s.store_id; -- Matches stockout store IDs to the Stores dataset.



-- Purpose: Standardise transaction fields and prepare data for analysis while preserving all original records.

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.transactions_cleaned
AS

SELECT
    TRIM(transaction_id) AS transaction_id, -- Removes unwanted spaces from transaction IDs.
    TRIM(store_id) AS store_id, -- Standardises store IDs.
    TRY_CAST(transaction_date AS DATE) AS transaction_date, -- Converts transaction dates into DATE format.
    INITCAP(TRIM(day_of_week)) AS day_of_week, -- Standardises weekday names.
    NULLIF(TRIM(customer_id), '') AS customer_id, -- Converts blank customer IDs to NULL while preserving non-loyalty transactions.
    INITCAP(TRIM(is_loyalty_member)) AS is_loyalty_member, -- Standardises loyalty membership values.
    num_items, -- Retains the original number of items purchased.
    basket_value_zar, -- Retains the original basket value in South African Rand.
    INITCAP(TRIM(payment_method)) AS payment_method -- Standardises payment method names.

FROM freshmart.freshmartdataset.transactions; 



-- VALIDATING CLEANED TRANSACTIONS TABLE
-- Purpose: Confirming that all original transaction records were retained.

SELECT
    COUNT(*) AS cleaned_total_records, -- Counts all records in the cleaned table.
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids, -- Counts unique transaction IDs.
    SUM(
        CASE
            WHEN transaction_date IS NULL THEN 1 ELSE 0
        END
    ) AS invalid_or_missing_dates -- Checks for missing or invalid dates.

FROM freshmart.freshmartdataset.transactions_cleaned; -- Uses the cleaned Transactions table.



-- SECTION 7: DATA CLEANING – STORES
-- Purpose: Standardise store information and convert competitor opening dates into DATE format.

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.stores_cleaned
AS

SELECT
    TRIM(store_id) AS store_id, -- Removes unwanted spaces from store IDs.
    TRIM(store_name) AS store_name, -- Standardises store names.
    INITCAP(TRIM(province)) AS province, -- Standardises province names.
    INITCAP(TRIM(store_format)) AS store_format, -- Standardises store formats.
    floor_area_sqm, -- Retains the original store floor area.
    opened_year, -- Retains the original store opening year.
    TRIM(region_manager) AS region_manager, -- Removes unwanted spaces from manager names.
    INITCAP(TRIM(has_nearby_competitor)) AS has_nearby_competitor, -- Standardises competitor status.
    TRY_CAST(competitor_open_date AS DATE) AS competitor_open_date -- Converts competitor opening dates into DATE format and preserves NULL values.

FROM freshmart.freshmartdataset.stores; -- Uses the original Stores table.



-- Purpose: Confirm that all store records were retained and competitor opening dates were correctly handled.

SELECT
    COUNT(*) AS cleaned_total_records, -- Counts all cleaned store records.
    COUNT(DISTINCT store_id) AS unique_store_ids, -- Counts unique store IDs.
    SUM(
        CASE
            WHEN competitor_open_date IS NULL THEN 1 ELSE 0
        END
    ) AS missing_competitor_dates, -- Counts stores without competitor opening dates.

    SUM(
        CASE
            WHEN has_nearby_competitor = 'Yes'  AND competitor_open_date IS NULL  THEN 1  ELSE 0
        END
    ) AS competitors_missing_dates -- Checks for missing dates among competitor stores.
FROM freshmart.freshmartdataset.stores_cleaned; -- Uses the cleaned Stores table.

-- Purpose: Standardise stockout records and convert stockout dates into DATE format.
-- Original records are preserved.

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.stockouts_cleaned
AS

SELECT
    TRIM(stockout_id) AS stockout_id, -- Removes unwanted spaces from stockout IDs.
    TRIM(store_id) AS store_id, -- Standardises store IDs.
    TRY_CAST(date AS DATE) AS stockout_date, -- Converts stockout dates into DATE format.
    TRIM(category) AS category, -- Removes unwanted spaces from categories.
    duration_hours, -- Retains the recorded stockout duration.
    TRIM(note) AS note -- Removes unwanted spaces from notes.
FROM freshmart.freshmartdataset.stockouts; 


-- VALIDATING CLEANED STOCKOUTS TABLE
-- Purpose: Confirming all stockout records were retained and dates and durations are valid.

SELECT
    COUNT(*) AS cleaned_total_records, -- Counts all cleaned stockout records.
    COUNT(DISTINCT stockout_id) AS unique_stockout_ids, -- Counts unique stockout IDs.
    SUM(
        CASE
            WHEN stockout_date IS NULL THEN 1  ELSE 0
        END
    ) AS invalid_or_missing_dates, -- Checks for invalid or missing dates.

    SUM(
        CASE
            WHEN duration_hours IS NULL OR duration_hours <= 0 THEN 1  ELSE 0
        END
    ) AS invalid_durations -- Checks for missing or non-positive durations.
FROM freshmart.freshmartdataset.stockouts_cleaned; 


-- CREATE DAILY STOCKOUT SUMMARY
-- Purpose: Summarise stockout events by store and date before joining them to transaction records.

CREATE OR REPLACE TEMP VIEW stockouts_daily_summary AS
SELECT
    store_id, -- Identifies the store.
    stockout_date, -- Identifies the stockout date.
    COUNT(*) AS stockout_events, -- Counts stockout events.
    SUM(duration_hours) AS total_stockout_hours, -- Adds stockout hours.
    COUNT(DISTINCT category) AS affected_categories -- Counts affected categories.

FROM freshmart.freshmartdataset.stockouts_cleaned -- Uses cleaned stockout records.

GROUP BY
    store_id, -- Groups events by store.
    stockout_date; -- Groups events by date.


    -- VALIDATE DAILY STOCKOUT SUMMARY
-- Purpose: Checking the number of stockout store-days and total stockout events and hours.

SELECT
    COUNT(*) AS total_stockout_store_days, -- Counts unique store-date combinations.
    SUM(stockout_events) AS total_stockout_events, -- Counts all stockout events.
    SUM(total_stockout_hours) AS total_stockout_hours, -- Adds all stockout hours.
    SUM(affected_categories) AS total_affected_categories -- Adds affected categories across store-days.

FROM stockouts_daily_summary; -- Uses the daily summary view.

-- Create the final table by combining the three cleaned datasets.

CREATE OR REPLACE TABLE
freshmart.freshmartdataset.freshmart_analysis_table
AS

SELECT
    t.transaction_id, -- Keeps the unique transaction ID.
    t.store_id, -- Identifies the store.
    t.transaction_date, -- Keeps the transaction date.
    t.day_of_week, -- Keeps the day of the week.
    t.customer_id, -- Keeps the customer ID where available.
    t.is_loyalty_member, -- Identifies loyalty membership.
    t.num_items, -- Keeps the number of items purchased.
    t.basket_value_zar, -- Keeps the basket value in Rand.
    t.payment_method, -- Keeps the payment method.

    s.store_name, -- Adds the store name.
    s.province, -- Adds the store province.
    s.store_format, -- Adds the store format.
    s.floor_area_sqm, -- Adds the store floor area.
    s.opened_year, -- Adds the store opening year.
    s.region_manager, -- Adds the regional manager.
    s.has_nearby_competitor, -- Adds competitor presence.
    s.competitor_open_date, -- Adds the competitor opening date.

    COALESCE(d.stockout_events, 0) AS stockout_events, -- Uses zero when no stockout was recorded.
    COALESCE(d.total_stockout_hours, 0) AS stockout_hours, -- Uses zero when no stockout hours were recorded.
    COALESCE(d.affected_categories, 0) AS affected_categories -- Uses zero when no category was affected.

FROM freshmart.freshmartdataset.transactions_cleaned t -- Starts with all cleaned transactions.

LEFT JOIN freshmart.freshmartdataset.stores_cleaned s -- Adds store information.
    ON t.store_id = s.store_id -- Matches transactions to their stores.

LEFT JOIN stockouts_daily_summary d -- Adds daily stockout information.
    ON t.store_id = d.store_id -- Matches the store.
    AND t.transaction_date = d.stockout_date; -- Matches the transaction date.


--  VALIDATING THE FINAL ANALYSIS TABLE
-- Purpose: Confirming that all transactions were retained and that store and stockout information was joined correctly.

SELECT
    COUNT(*) AS total_records, -- Counts all records in the final table.
    COUNT(DISTINCT transaction_id) AS unique_transactions, -- Counts unique transactions.
    SUM(
        CASE 
        WHEN store_name IS NULL THEN 1 ELSE 0
        END
    ) AS missing_store_details, -- Checks for unmatched store records.

    SUM(
        CASE
            WHEN stockout_events IS NULL OR stockout_hours IS NULL OR affected_categories IS NULL THEN 1 ELSE 0
        END
    ) AS missing_stockout_values -- Checks for missing stockout values.

FROM freshmart.freshmartdataset.freshmart_analysis_table; 

-- OVERALL BUSINESS PERFORMANCE ANALYSIS
-- Purpose: Establishing the overall FreshMart performance baseline

SELECT
    COUNT(*) AS total_transactions, -- Counts all transactions.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts unique stores.
    COUNT(DISTINCT customer_id) AS unique_loyalty_customers, -- Counts customers with available IDs.
    SUM(num_items) AS total_items_sold, -- Adds all items purchased.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar, -- Adds all basket values.
    ROUND( SUM(basket_value_zar) / SUM(num_items),
        2
    ) AS average_value_per_item_zar -- Calculates average revenue per item.

FROM freshmart.freshmartdataset.freshmart_analysis_table;


-- MONTHLY BUSINESS PERFORMANCE
-- Purpose: Comparing transaction activity and basket performance by month.

SELECT
    MONTH(transaction_date) AS month_number, -- Extracts the month number.
    DATE_FORMAT(transaction_date, 'MMMM') AS month_name, -- Displays the month name.
    COUNT(*) AS total_transactions, -- Counts monthly transactions.
    SUM(num_items) AS total_items_sold, -- Calculates monthly items sold.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total monthly basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
GROUP BY
    MONTH(transaction_date), -- Groups by month number.
    DATE_FORMAT(transaction_date, 'MMMM') -- Groups by month name.

ORDER BY
    month_number; -- Displays January through December in order

    -- FIRST HALF VS SECOND HALF PERFORMANCE
-- Purpose: Comparing business performance between the two halves of 2025.

SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half' ELSE 'Second Half'
    END AS year_period, -- Classifies transactions into six-month periods.
    COUNT(*) AS total_transactions, -- Counts transactions in each period.
    SUM(num_items) AS total_items_sold, -- Adds items sold in each period.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'ELSE 'Second Half'
    END -- Groups transactions into the two periods.

ORDER BY
    year_period; -- Displays the two periods


    -- LOYALTY VS NON-LOYALTY PERFORMANCE
-- Purpose: Comparing purchasing behaviour by loyalty membership.

SELECT
    is_loyalty_member, -- Identifies loyalty membership status.
    COUNT(*) AS total_transactions, -- Counts transactions.
    COUNT(DISTINCT customer_id) AS unique_customers, -- Counts identified customers.
    SUM(num_items) AS total_items_sold, -- Adds items purchased.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.

FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.

GROUP BY
    is_loyalty_member -- Separates loyalty and non-loyalty transactions.
ORDER BY
    is_loyalty_member; -- Displays the membership groups.



-- Purpose: Understand how transactions are distributed across different basket sizes.

WITH basket_categories AS (
    SELECT
        CASE
            WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
            WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
            WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
            WHEN num_items >= 21 THEN 'Very Large (21+)'
            ELSE 'Invalid'
        END AS basket_size, -- Classifies each transaction by basket size.

        num_items, -- Retains the number of items.
        basket_value_zar -- Retains the basket value.

    FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
)

SELECT
    basket_size, -- Displays the basket category.

    COUNT(*) AS total_transactions, -- Counts transactions in each category.
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_transactions, -- Calculates each category's share.
    ROUND(AVG(num_items), 2) AS average_items, -- Calculates average items per category.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar -- Calculates average basket value.

FROM basket_categories -- Uses the classified transactions.
GROUP BY basket_size -- Groups transactions by basket category.

ORDER BY
    CASE basket_size
        WHEN 'Small (1-5)' THEN 1
        WHEN 'Medium (6-10)' THEN 2
        WHEN 'Large (11-20)' THEN 3
        WHEN 'Very Large (21+)' THEN 4
        ELSE 5
    END; -- Keeps basket categories in logical order


    --- STORING FORMAT PERFORMANCE
-- Purpose: Comparing basket performance across store formats.

SELECT
    store_format, -- Identifies the store format.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts stores in each format.
    COUNT(*) AS total_transactions, -- Counts transactions.
    SUM(num_items) AS total_items_sold, -- Adds items sold.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
GROUP BY store_format -- Groups results by store format.
ORDER BY store_format; -- Sorts store formats alphabetically.


--  PROVINCE PERFORMANCE
-- Purpose: Comparing basket performance across provinces.

SELECT
    province, -- Identifies the province.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts stores in each province.
    COUNT(*) AS total_transactions, -- Counts transactions.
    SUM(num_items) AS total_items_sold, -- Adds items sold.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.

GROUP BY province -- Groups results by province.
ORDER BY province; -- Sorts provinces alphabetically.


--COMPETITOR PRESENCE ANALYSIS
-- Purpose: Compare basket performance at stores with and without nearby competitors.

SELECT
    has_nearby_competitor, -- Identifies nearby competitor presence.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts stores in each group.
    COUNT(*) AS total_transactions, -- Counts transactions.
    SUM(num_items) AS total_items_sold, -- Adds items sold.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
GROUP BY has_nearby_competitor -- Groups stores by competitor presence.
ORDER BY has_nearby_competitor; -- Displays both groups.


--  STOCKOUT VS NON-STOCKOUT PERFORMANCE
-- Purpose: Compare customer basket behaviour on dates with and without recorded stockout events.

SELECT
    CASE
        WHEN stockout_events > 0 THEN 'Stockout Day'  ELSE 'No Recorded Stockout'
    END AS stockout_status, -- Classifies transactions by stockout presence.
    COUNT(*) AS total_transactions, -- Counts transactions.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts affected stores.
    SUM(num_items) AS total_items_sold, -- Adds items purchased.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.

GROUP BY
    CASE
        WHEN stockout_events > 0 THEN 'Stockout Day' ELSE 'No Recorded Stockout'
    END -- Groups transactions by stockout status.

ORDER BY stockout_status; -- Displays both groups

--  PAYMENT METHOD PERFORMANCE
-- Purpose: Comparing basket behaviour across payment methods.

SELECT
    payment_method, -- Identifies the payment method.
    COUNT(*) AS total_transactions, -- Counts transactions.
    SUM(num_items) AS total_items_sold, -- Adds items purchased.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
GROUP BY payment_method -- Groups transactions by payment method.
ORDER BY payment_method; -- Sorts payment methods alphabetically


--  DAY-OF-WEEK PERFORMANCE
-- Purpose: Comparing customer basket behaviour across weekdays.

SELECT
    day_of_week, -- Identifies the transaction day.
    COUNT(*) AS total_transactions, -- Counts transactions.
    SUM(num_items) AS total_items_sold, -- Adds items purchased.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value_zar, -- Calculates average basket value.
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value_zar -- Calculates total basket value.

FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.

GROUP BY day_of_week -- Groups transactions by weekday.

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
    END; -- Displays days in calendar order


--  COMPETITOR OPENING ANALYSIS
-- Purpose: Investigating basket performance before and after nearby competitors opened 
--  IDENTIFYING STORES WITH NEARBY COMPETITORS
-- Purpose: List stores with recorded competitor opening dates.

SELECT DISTINCT
    store_id, -- Identifies the FreshMart store.
    store_name, -- Displays the store name.
    province, -- Identifies the province.
    store_format, -- Displays the store format.
    has_nearby_competitor, -- Confirms competitor presence.
    competitor_open_date -- Displays the competitor opening date.

FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.

WHERE has_nearby_competitor = 'Yes' -- Includes stores with nearby competitors.
  AND competitor_open_date IS NOT NULL -- Requires a recorded opening date.

ORDER BY competitor_open_date, store_id; -- Sorts by opening date and store ID.


--  BASKET PERFORMANCE BEFORE AND AFTER COMPETITOR OPENING
-- Purpose: Compare average basket values before and after a nearby competitor opened at each FreshMart store.

SELECT
    store_id, -- Identifies the FreshMart store.
    store_name, -- Displays the store name.
    competitor_open_date, -- Shows the competitor opening date.

    ROUND(AVG(
        CASE
            WHEN transaction_date < competitor_open_date THEN basket_value_zar
        END
    ), 2) AS average_basket_before, -- Calculates the average before opening.

    ROUND(AVG(
        CASE
            WHEN transaction_date >= competitor_open_date THEN basket_value_zar
        END
    ), 2) AS average_basket_after, -- Calculates the average from opening date onward.

    ROUND(
        AVG(CASE WHEN transaction_date >= competitor_open_date THEN basket_value_zar END)
        -
        AVG(CASE WHEN transaction_date < competitor_open_date THEN basket_value_zar END),
        2
    ) AS basket_value_change -- Calculates the difference after versus before.

FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.
WHERE has_nearby_competitor = 'Yes' -- Includes competitor stores only.
  AND competitor_open_date IS NOT NULL -- Requires a recorded opening date.

GROUP BY
    store_id,
    store_name,
    competitor_open_date -- Calculates results separately for each store.

ORDER BY basket_value_change; -- Sorts from largest decline to smallest


--  OVERALL COMPETITOR-STORE BASKET CHANGE
-- Purpose: Calculating the average before-and-after basket values and the average change across the 12 competitor stores.

WITH store_performance AS (
    SELECT
        store_id, -- Identifies each store.

        AVG(CASE
            WHEN transaction_date < competitor_open_date THEN basket_value_zar
        END) AS average_before, -- Calculates the store's average before opening.

        AVG(CASE
            WHEN transaction_date >= competitor_open_date THEN basket_value_zar
        END) AS average_after -- Calculates the store's average after opening.
    FROM freshmart.freshmartdataset.freshmart_analysis_table
    WHERE has_nearby_competitor = 'Yes'AND competitor_open_date IS NOT NULL

    GROUP BY store_id -- Calculates one result per store.
)

SELECT
    COUNT(*) AS competitor_stores, -- Counts the stores analysed.
    ROUND(AVG(average_before), 2) AS overall_average_before, -- Averages the store-level before values.
    ROUND(AVG(average_after), 2) AS overall_average_after, -- Averages the store-level after values.
    ROUND(AVG(average_after - average_before), 2) AS average_basket_change -- Calculates the average store-level change.

FROM store_performance;

--  COMPETITOR STORES VS CONTROL STORES
-- Purpose: Compare basket performance between stores with nearby competitors and stores without competitors

SELECT
    CASE
        WHEN has_nearby_competitor = 'Yes'
        THEN 'Treatment - Competitor'
        ELSE 'Control - No Competitor'
    END AS competitor_group, -- Separates competitor stores from control stores.

    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period, -- Separates January-June from July-December.
    COUNT(*) AS total_transactions, -- Counts transactions.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts stores in each group.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value -- Calculates average basket value.

FROM freshmart.freshmartdataset.freshmart_analysis_table -- Uses the final analysis table.

GROUP BY
    CASE
        WHEN has_nearby_competitor = 'Yes'
        THEN 'Treatment - Competitor'
        ELSE 'Control - No Competitor'
    END,
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END

ORDER BY
    competitor_group,
    year_period;


    -- DIFFERENCE-IN-DIFFERENCES ANALYSIS
-- Purpose: Compare the change in average basket value between competitor stores and control stores.

WITH group_performance AS (

    SELECT
        CASE
            WHEN has_nearby_competitor = 'Yes'
            THEN 'Treatment'
            ELSE 'Control'
        END AS competitor_group, -- Separates treatment and control stores.

        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN 'First Half'
            ELSE 'Second Half'
        END AS year_period, -- Separates the two six-month periods.

        AVG(basket_value_zar) AS average_basket_value -- Calculates average basket value.

    FROM freshmart.freshmartdataset.freshmart_analysis_table

    GROUP BY
        CASE
            WHEN has_nearby_competitor = 'Yes'
            THEN 'Treatment'
            ELSE 'Control'
        END,
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN 'First Half'
            ELSE 'Second Half'
        END
),

changes AS (

    SELECT
        competitor_group, -- Identifies the comparison group.

        MAX(CASE
            WHEN year_period = 'First Half'
            THEN average_basket_value
        END) AS first_half_average, -- Gets the first-half average.

        MAX(CASE
            WHEN year_period = 'Second Half'
            THEN average_basket_value
        END) AS second_half_average -- Gets the second-half average.

    FROM group_performance

    GROUP BY competitor_group
)

SELECT
    competitor_group, -- Displays the group.
    ROUND(first_half_average, 2) AS first_half_average, -- Shows the first-half value.
    ROUND(second_half_average, 2) AS second_half_average, -- Shows the second-half value.
    ROUND(second_half_average - first_half_average, 2) AS basket_value_change -- Calculates the change.

FROM changes
UNION ALL
SELECT
    'Difference-in-Differences' AS competitor_group, -- Labels the final estimate.
    NULL AS first_half_average, -- Not applicable to the estimate.
    NULL AS second_half_average, -- Not applicable to the estimate.
    ROUND(
        (t.second_half_average - t.first_half_average)
        -
        (c.second_half_average - c.first_half_average),
        2
    ) AS basket_value_change -- Calculates the additional decline in treatment stores.

FROM changes t
CROSS JOIN changes c
WHERE t.competitor_group = 'Treatment'
  AND c.competitor_group = 'Control';


-- OVERALL STOCKOUT SUMMARY
-- Purpose: Summarising the recorded stockout events and their duration.

SELECT
    COUNT(*) AS total_stockout_events, -- Counts all recorded stockout events.
    COUNT(DISTINCT store_id) AS affected_stores, -- Counts stores with recorded stockouts.
    COUNT(DISTINCT stockout_date) AS affected_dates, -- Counts distinct dates with stockouts.
    SUM(duration_hours) AS total_stockout_hours, -- Adds all recorded stockout hours.
    ROUND(AVG(duration_hours), 2) AS average_stockout_duration_hours, -- Calculates average event duration.
    MIN(stockout_date) AS first_stockout_date, -- Shows the first recorded stockout date.
    MAX(stockout_date) AS last_stockout_date -- Shows the last recorded stockout date.

FROM freshmart.freshmartdataset.stockouts_cleaned; 


-- STOCKOUT EVENTS BY STORE
-- Purpose: Identifying stores with the highest recorded number of stockout events and stockout hours.

SELECT
    s.store_id, -- Identifies the store.
    s.store_name, -- Displays the store name.
    s.province, -- Shows the province
    COUNT(o.stockout_id) AS total_stockout_events, -- Counts stockout events.
    SUM(o.duration_hours) AS total_stockout_hours, -- Calculates total stockout hours.
    ROUND(AVG(o.duration_hours), 2) AS average_duration_hours -- Calculates average event duration.

FROM freshmart.freshmartdataset.stockouts_cleaned o

LEFT JOIN freshmart.freshmartdataset.stores_cleaned s
    ON o.store_id = s.store_id -- Matches stockout records to store details.

GROUP BY
    s.store_id,
    s.store_name,
    s.province

ORDER BY total_stockout_events DESC; -- Ranks stores by event count


--  STOCKOUT EVENTS BY MONTH
-- Purpose: Identify monthly stockout patterns.

SELECT
    MONTH(stockout_date) AS month_number, -- Extracts the month number.
    DATE_FORMAT(stockout_date, 'MMMM') AS month_name, -- Displays the month name.
    COUNT(*) AS total_stockout_events, -- Counts monthly stockout events.
    COUNT(DISTINCT store_id) AS affected_stores, -- Counts affected stores.
    SUM(duration_hours) AS total_stockout_hours, -- Calculates total stockout hours.
    ROUND(AVG(duration_hours), 2) AS average_duration_hours -- Calculates average event duration.
FROM freshmart.freshmartdataset.stockouts_cleaned
GROUP BY
    MONTH(stockout_date),
    DATE_FORMAT(stockout_date, 'MMMM')
ORDER BY month_number; -- Displays months 


--  STOCKOUT IMPACT ON BASKET PERFORMANCE
-- Purpose: Compare basket performance on recorded stockout days and days without recorded stockouts.

SELECT
    CASE
        WHEN stockout_events > 0
        THEN 'Recorded Stockout Day'
        ELSE 'No Recorded Stockout'
    END AS stockout_status, -- Classifies transactions by stockout status.
    COUNT(*) AS total_transactions, -- Counts transactions.
    COUNT(DISTINCT store_id) AS total_stores, -- Counts stores.
    SUM(num_items) AS total_items_sold, -- Adds items purchased.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value -- Calculates average basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN stockout_events > 0
        THEN 'Recorded Stockout Day'
        ELSE 'No Recorded Stockout'
    END

ORDER BY stockout_status;


--  STOCKOUT IMPACT BY STORE
-- Purpose: Compare average basket values on recorded stockout and non-stockout days for affected stores.

SELECT
    store_id, -- Identifies the store.
    store_name, -- Displays the store name.

    COUNT(*) AS total_transactions, -- Counts all transactions.

    SUM(CASE
        WHEN stockout_events > 0 THEN 1
        ELSE 0
    END) AS stockout_day_transactions, -- Counts transactions on recorded stockout days.

    ROUND(AVG(CASE
        WHEN stockout_events > 0 THEN basket_value_zar
    END), 2) AS average_basket_on_stockout_days, -- Calculates basket value on stockout days.

    ROUND(AVG(CASE
        WHEN stockout_events = 0 THEN basket_value_zar
    END), 2) AS average_basket_without_stockouts, -- Calculates basket value without recorded stockouts
    ROUND(
        AVG(CASE WHEN stockout_events > 0 THEN basket_value_zar END)
        -
        AVG(CASE WHEN stockout_events = 0 THEN basket_value_zar END),
        2
    ) AS basket_value_difference -- Calculates the difference between the two averages.
FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE store_id IN (
    SELECT DISTINCT store_id
    FROM freshmart.freshmartdataset.stockouts_cleaned
) -- Includes only the six stores with recorded stockouts.
GROUP BY
    store_id,
    store_name

ORDER BY basket_value_difference; -- Ranks stores by basket value difference.


--  STOCKOUT IMPACT ON BASKET SIZE
-- Purpose: Compare average items purchased on stockout days and days without recorded stockouts by store.

SELECT
    store_id, -- Identifies the store.
    store_name, -- Displays the store name.

    ROUND(AVG(CASE
        WHEN stockout_events > 0 THEN num_items
    END), 2) AS average_items_on_stockout_days, -- Calculates basket size on stockout days.

    ROUND(AVG(CASE
        WHEN stockout_events = 0 THEN num_items
    END), 2) AS average_items_without_stockouts, -- Calculates basket size without recorded stockouts.

    ROUND(
        AVG(CASE WHEN stockout_events > 0 THEN num_items END)
        -
        AVG(CASE WHEN stockout_events = 0 THEN num_items END),
        2
    ) AS average_items_difference -- Calculates the basket size difference.

FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE store_id IN (
    SELECT DISTINCT store_id
    FROM freshmart.freshmartdataset.stockouts_cleaned
)
GROUP BY
    store_id,
    store_name

ORDER BY average_items_difference;


--  STOCKOUT ANALYSIS SUMMARY
-- Purpose: Summarise overall basket performance differences between recorded stockout and non-stockout days.

SELECT
    ROUND(
        AVG(CASE WHEN stockout_events > 0 THEN num_items END), 2
    ) AS average_items_stockout_days, -- Average items on stockout days.

    ROUND(
        AVG(CASE WHEN stockout_events = 0 THEN num_items END), 2
    ) AS average_items_no_stockout, -- Average items without recorded stockouts.

    ROUND(
        AVG(CASE WHEN stockout_events > 0 THEN num_items END)
        -
        AVG(CASE WHEN stockout_events = 0 THEN num_items END), 2
    ) AS items_difference, -- Difference in average basket size.

    ROUND(
        AVG(CASE WHEN stockout_events > 0 THEN basket_value_zar END), 2
    ) AS average_value_stockout_days, -- Average basket value on stockout days.

    ROUND(
        AVG(CASE WHEN stockout_events = 0 THEN basket_value_zar END), 2
    ) AS average_value_no_stockout, -- Average basket value without recorded stockouts.

    ROUND(
        AVG(CASE WHEN stockout_events > 0 THEN basket_value_zar END)
        -
        AVG(CASE WHEN stockout_events = 0 THEN basket_value_zar END), 2
    ) AS basket_value_difference -- Difference in average basket value.
FROM freshmart.freshmartdataset.freshmart_analysis_table;


--  HYPOTHESIS TESTING – AVERAGE BASKET VALUE
-- Purpose: Calculate the group statistics needed to test the difference between first-half and second-half baskets.

SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period, -- Separates the two six-month periods.
    COUNT(*) AS total_transactions, -- Counts transactions in each period.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value, -- Calculates average basket value.
    ROUND(STDDEV_SAMP(basket_value_zar), 2) AS standard_deviation, -- Measures variation in basket values.
    ROUND(
        STDDEV_SAMP(basket_value_zar) / SQRT(COUNT(*)), 4
    ) AS standard_error -- Calculates the standard error.

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END
ORDER BY year_period DESC;


-- HYPOTHESIS TESTING – AVERAGE ITEMS PER BASKET
-- Purpose: Compare average basket size between the first and second half of 2025.

SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period, -- Separates the two periods.
    COUNT(*) AS total_transactions, -- Counts transactions.
    ROUND(AVG(num_items), 2) AS average_items_per_basket, -- Calculates average basket size.
    ROUND(STDDEV_SAMP(num_items), 2) AS standard_deviation, -- Measures variation in basket size.
    ROUND(
        STDDEV_SAMP(num_items) / SQRT(COUNT(*)), 4
    ) AS standard_error -- Calculates the standard error.
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END
ORDER BY year_period DESC;

--  HYPOTHESIS TESTING – LOYALTY VS NON-LOYALTY
-- Purpose: Compare average basket value between loyalty and non-loyalty transactions.

SELECT
    is_loyalty_member, -- Identifies loyalty membership.
    COUNT(*) AS total_transactions, -- Counts transactions.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value, -- Calculates average basket value.
    ROUND(STDDEV_SAMP(basket_value_zar), 2) AS standard_deviation, -- Measures variation.
    ROUND(
        STDDEV_SAMP(basket_value_zar) / SQRT(COUNT(*)), 4
    ) AS standard_error -- Calculates standard error.

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY is_loyalty_member
ORDER BY is_loyalty_member;


SELECT
    has_nearby_competitor, -- Groups stores by competitor presence.
    COUNT(*) AS total_transactions, -- Counts transactions.
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value, -- Calculates average basket value.
    ROUND(STDDEV_SAMP(basket_value_zar), 2) AS standard_deviation, -- Measures variation.
    ROUND(
        STDDEV_SAMP(basket_value_zar) / SQRT(COUNT(*)), 4
    ) AS standard_error -- Calculates standard error.

FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY has_nearby_competitor
ORDER BY has_nearby_competitor;

--  STORE-LEVEL PAIRED HYPOTHESIS TEST
-- Purpose: Comparing each store's average basket value between the first and second halves of 2025
WITH store_period_performance AS (
    SELECT
        store_id,
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN 'First Half'
            ELSE 'Second Half'
        END AS year_period,
        AVG(basket_value_zar) AS average_basket_value
    FROM freshmart.freshmartdataset.freshmart_analysis_table
    GROUP BY
        store_id,
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN 'First Half'
            ELSE 'Second Half'
        END
),

store_comparison AS (
    SELECT
        store_id,
        MAX(CASE WHEN year_period = 'First Half'
            THEN average_basket_value END) AS first_half_average,
        MAX(CASE WHEN year_period = 'Second Half'
            THEN average_basket_value END) AS second_half_average
    FROM store_period_performance
    GROUP BY store_id
)

SELECT
    COUNT(*) AS stores_compared,
    SUM(CASE WHEN second_half_average < first_half_average
        THEN 1 ELSE 0 END) AS stores_with_decrease,
    SUM(CASE WHEN second_half_average > first_half_average
        THEN 1 ELSE 0 END) AS stores_with_increase,
    ROUND(AVG(first_half_average), 2) AS average_first_half,
    ROUND(AVG(second_half_average), 2) AS average_second_half,
    ROUND(AVG(second_half_average - first_half_average), 2)
        AS average_store_change
FROM store_comparison
WHERE first_half_average IS NOT NULL
  AND second_half_average IS NOT NULL;


--  HYPOTHESIS TESTING SUMMARY
-- Purpose: Summarises the statistical findings and business implications of the hypothesis tests
SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period,

    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END AS basket_size,

    COUNT(*) AS total_transactions,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (
            PARTITION BY
                CASE
                    WHEN MONTH(transaction_date) BETWEEN 1 AND 6
                    THEN 'First Half'
                    ELSE 'Second Half'
                END
        ), 2
    ) AS percentage_of_transactions

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END,
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END

ORDER BY
    year_period,
    basket_size;


-- AVERAGE BASKET VALUE BY BASKET SIZE
-- Purpose: Compare spending across basket-size categories between the first and second halves of 2025
SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period,

    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END AS basket_size,

    COUNT(*) AS total_transactions,

    ROUND(AVG(num_items), 2) AS average_items,

    ROUND(AVG(basket_value_zar), 2) AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END,
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END

ORDER BY
    year_period,
    basket_size;

--  BASKET SIZE BY LOYALTY MEMBERSHIP
-- Purpose: Comparing basket-size patterns between loyalty and non-loyalty transactions
SELECT
    is_loyalty_member,

    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END AS basket_size,

    COUNT(*) AS total_transactions,

    ROUND(AVG(num_items), 2) AS average_items,

    ROUND(AVG(basket_value_zar), 2) AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    is_loyalty_member,
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END

ORDER BY
    is_loyalty_member,
    basket_size;

--  BASKET SIZE BY STORE FORMAT
-- Purpose: Examine basket-size patterns across FreshMart's different store formats
SELECT
    store_format,

    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END AS basket_size,

    COUNT(*) AS total_transactions,
    ROUND(AVG(num_items), 2) AS average_items,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    store_format,
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END

ORDER BY
    store_format,
    basket_size;

--  BASKET SIZE BY PROVINCE
-- Purpose: Compare customer basket-size patterns across FreshMart's operating provinces
SELECT
    province,

    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END AS basket_size,

    COUNT(*) AS total_transactions,
    ROUND(AVG(num_items), 2) AS average_items,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    province,
    CASE
        WHEN num_items BETWEEN 1 AND 5 THEN 'Small (1-5)'
        WHEN num_items BETWEEN 6 AND 10 THEN 'Medium (6-10)'
        WHEN num_items BETWEEN 11 AND 20 THEN 'Large (11-20)'
        ELSE 'Very Large (21+)'
    END

ORDER BY
    province,
    basket_size;

--  CUSTOMER SHOPPING BEHAVIOUR ANALYSIS
-- Purpose: Investigate customer shopping patterns and identify behavioural changes during 2025.
--TRANSACTIONS BY DAY OF THE WEEK

SELECT
    day_of_week,
    COUNT(*) AS total_transactions,
    SUM(num_items) AS total_items_sold,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value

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
    END;


--  SHOPPING BEHAVIOUR BY PAYMENT METHOD
-- Purpose: Compare transaction volumes, basket sizes and spending across payment methods
SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(num_items) AS total_items_sold,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY payment_method

ORDER BY total_transactions DESC;

--  LOYALTY SHOPPING PATTERNS BY DAY
-- Purpose: Comparing loyalty and non-loyalty shopping activity across the days of the week

SELECT
    day_of_week,
    is_loyalty_member,
    COUNT(*) AS total_transactions,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    day_of_week,
    is_loyalty_member

ORDER BY
    CASE day_of_week
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END,
    is_loyalty_member;

-- DAY-OF-WEEK PERFORMANCE BY PERIOD
-- Purpose: Compare daily shopping performance between the first and second halves of 2025
SELECT
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period,

    day_of_week,

    COUNT(*) AS total_transactions,

    ROUND(AVG(num_items), 2) AS average_items_per_basket,

    ROUND(AVG(basket_value_zar), 2) AS average_basket_value,

    ROUND(SUM(basket_value_zar), 2) AS total_basket_value

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN 'First Half'
        ELSE 'Second Half'
    END,
    day_of_week

ORDER BY
    year_period,
    CASE day_of_week
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END;

-- STORE PERFORMANCE ANALYSIS
-- Purpose: Identify store-level performance patterns and highlight stores requiring management attention.

--OVERALL STORE PERFORMANCE
SELECT
    store_id,
    store_name,
    province,
    store_format,
    COUNT(*) AS total_transactions,
    SUM(num_items) AS total_items_sold,
    ROUND(AVG(num_items), 2) AS average_items_per_basket,
    ROUND(AVG(basket_value_zar), 2) AS average_basket_value,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value
FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    store_id,
    store_name,
    province,
    store_format

ORDER BY
    average_basket_value DESC;

    --  STORE PERFORMANCE – FIRST HALF VS SECOND HALF
    -- Compare each store's performance between the first and second halves of 2025

SELECT
    store_id,
    store_name,
    province,
    store_format,

    COUNT(CASE WHEN MONTH(transaction_date) BETWEEN 1 AND 6
          THEN 1 END) AS first_half_transactions,

    COUNT(CASE WHEN MONTH(transaction_date) BETWEEN 7 AND 12
          THEN 1 END) AS second_half_transactions,

    ROUND(AVG(CASE WHEN MONTH(transaction_date) BETWEEN 1 AND 6
          THEN basket_value_zar END), 2) AS first_half_average_basket,

    ROUND(AVG(CASE WHEN MONTH(transaction_date) BETWEEN 7 AND 12
          THEN basket_value_zar END), 2) AS second_half_average_basket,

    ROUND(
        AVG(CASE WHEN MONTH(transaction_date) BETWEEN 7 AND 12
            THEN basket_value_zar END)
        -
        AVG(CASE WHEN MONTH(transaction_date) BETWEEN 1 AND 6
            THEN basket_value_zar END),
        2
    ) AS basket_value_change,

    ROUND(AVG(CASE WHEN MONTH(transaction_date) BETWEEN 1 AND 6
          THEN num_items END), 2) AS first_half_average_items,

    ROUND(AVG(CASE WHEN MONTH(transaction_date) BETWEEN 7 AND 12
          THEN num_items END), 2) AS second_half_average_items

FROM freshmart.freshmartdataset.freshmart_analysis_table

GROUP BY
    store_id,
    store_name,
    province,
    store_format

ORDER BY basket_value_change ASC;

--  STORE PERFORMANCE BY STORE FORMAT
SELECT
    store_format,
    COUNT(DISTINCT store_id) AS total_stores,
    SUM(CASE WHEN year_period = 'First Half' THEN 1 ELSE 0 END) AS first_half_transactions,
    SUM(CASE WHEN year_period = 'Second Half' THEN 1 ELSE 0 END) AS second_half_transactions,
    ROUND(AVG(CASE WHEN year_period = 'First Half' THEN basket_value_zar END), 2) AS first_half_average_basket,
    ROUND(AVG(CASE WHEN year_period = 'Second Half' THEN basket_value_zar END), 2) AS second_half_average_basket,
    ROUND(
        AVG(CASE WHEN year_period = 'Second Half' THEN basket_value_zar END)
        - AVG(CASE WHEN year_period = 'First Half' THEN basket_value_zar END),
        2
    ) AS basket_value_change,
    ROUND(AVG(CASE WHEN year_period = 'First Half' THEN num_items END), 2) AS first_half_average_items,
    ROUND(AVG(CASE WHEN year_period = 'Second Half' THEN num_items END), 2) AS second_half_average_items
FROM (
    SELECT
        *,
        CASE
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'First Half'
            ELSE 'Second Half'
        END AS year_period
    FROM freshmart.freshmartdataset.freshmart_analysis_table
) AS period_data
GROUP BY store_format
ORDER BY basket_value_change;

--  STORE PERFORMANCE BY PROVINCE
SELECT
    province,
    COUNT(DISTINCT store_id) AS total_stores,
    COUNT(*) AS total_transactions,
    ROUND(AVG(CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN basket_value_zar
    END), 2) AS first_half_average_basket,
    ROUND(AVG(CASE
        WHEN MONTH(transaction_date) BETWEEN 7 AND 12
        THEN basket_value_zar
    END), 2) AS second_half_average_basket,
    ROUND(
        AVG(CASE WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN basket_value_zar END)
        - AVG(CASE WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN basket_value_zar END),
        2
    ) AS basket_value_change,
    ROUND(AVG(CASE
        WHEN MONTH(transaction_date) BETWEEN 1 AND 6
        THEN num_items
    END), 2) AS first_half_average_items,
    ROUND(AVG(CASE
        WHEN MONTH(transaction_date) BETWEEN 7 AND 12
        THEN num_items
    END), 2) AS second_half_average_items
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY province
ORDER BY basket_value_change;

--  STORES REQUIRING MANAGEMENT ATTENTION
SELECT
    store_id,
    store_name,
    province,
    store_format,
    COUNT(*) AS second_half_transactions,
    ROUND(AVG(basket_value_zar), 2) AS second_half_average_basket,
    ROUND(AVG(num_items), 2) AS second_half_average_items,
    ROUND(SUM(basket_value_zar), 2) AS second_half_total_basket_value
FROM freshmart.freshmartdataset.freshmart_analysis_table
WHERE MONTH(transaction_date) BETWEEN 7 AND 12
GROUP BY
    store_id,
    store_name,
    province,
    store_format
ORDER BY second_half_average_basket ASC
LIMIT 5;

-- SECTION 19: FINAL DATA VALIDATION
-- Purpose: Confirm the final analysis table is complete and contains no duplicate transaction records.
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT transaction_id) AS unique_transactions,

    SUM(CASE
        WHEN transaction_id IS NULL THEN 1
        ELSE 0
    END) AS missing_transaction_ids,

    SUM(CASE
        WHEN store_id IS NULL THEN 1
        ELSE 0
    END) AS missing_store_ids,

    SUM(CASE
        WHEN transaction_date IS NULL THEN 1
        ELSE 0
    END) AS missing_transaction_dates,

    SUM(CASE
        WHEN num_items IS NULL OR num_items <= 0 THEN 1
        ELSE 0
    END) AS invalid_item_counts,

    SUM(CASE
        WHEN basket_value_zar IS NULL OR basket_value_zar <= 0 THEN 1
        ELSE 0
    END) AS invalid_basket_values

FROM freshmart.freshmartdataset.freshmart_analysis_table;

--  STORE COVERAGE VALIDATION
SELECT
    COUNT(DISTINCT store_id) AS total_stores,
    COUNT(DISTINCT province) AS total_provinces,
    COUNT(DISTINCT store_format) AS total_store_formats,
    COUNT(DISTINCT transaction_date) AS transaction_days,
    MIN(transaction_date) AS first_transaction_date,
    MAX(transaction_date) AS last_transaction_date
FROM freshmart.freshmartdataset.freshmart_analysis_table;

-- MONTHLY TRANSACTION VALIDATION
SELECT
    MONTH(transaction_date) AS month_number,
    DATE_FORMAT(transaction_date, 'MMMM') AS month_name,
    COUNT(*) AS total_transactions,
    SUM(num_items) AS total_items_sold,
    ROUND(SUM(basket_value_zar), 2) AS total_basket_value
FROM freshmart.freshmartdataset.freshmart_analysis_table
GROUP BY
    MONTH(transaction_date),
    DATE_FORMAT(transaction_date, 'MMMM')
ORDER BY month_number;

--  TRANSACTION VALIDATION BY STORE
SELECT
    COUNT(*) AS stores_with_transactions,
    MIN(store_transactions) AS lowest_store_transactions,
    MAX(store_transactions) AS highest_store_transactions,
    SUM(store_transactions) AS total_transactions
FROM (
    SELECT
        store_id,
        COUNT(*) AS store_transactions
    FROM freshmart.freshmartdataset.freshmart_analysis_table
    GROUP BY store_id
) AS store_summary;

--  STOCKOUT DATA VALIDATION
SELECT
    COUNT(*) AS total_stockout_records,
    COUNT(DISTINCT stockout_id) AS unique_stockout_records,
    COUNT(DISTINCT store_id) AS affected_stores,
    MIN(stockout_date) AS first_stockout_date,
    MAX(stockout_date) AS last_stockout_date,
    SUM(duration_hours) AS total_stockout_hours
FROM freshmart.freshmartdataset.stockouts_cleaned;

-- CLEANED STORE DATA VALIDATION
SELECT
    COUNT(*) AS total_store_records,
    COUNT(DISTINCT store_id) AS unique_store_ids,
    SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END) AS missing_store_ids,
    SUM(CASE WHEN store_name IS NULL OR TRIM(store_name) = '' THEN 1 ELSE 0 END) AS missing_store_names,
    SUM(CASE WHEN province IS NULL OR TRIM(province) = '' THEN 1 ELSE 0 END) AS missing_provinces,
    SUM(CASE WHEN store_format IS NULL OR TRIM(store_format) = '' THEN 1 ELSE 0 END) AS missing_store_formats
FROM freshmart.freshmartdataset.stores_cleaned;

-- CLEANED TRANSACTION DATA VALIDATION
SELECT
    COUNT(*) AS total_transaction_records,
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids,
    SUM(CASE WHEN transaction_id IS NULL THEN 1 ELSE 0 END) AS missing_transaction_ids,
    SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END) AS missing_store_ids,
    SUM(CASE WHEN transaction_date IS NULL THEN 1 ELSE 0 END) AS missing_transaction_dates,
    SUM(CASE WHEN num_items IS NULL OR num_items <= 0 THEN 1 ELSE 0 END) AS invalid_item_counts,
    SUM(CASE WHEN basket_value_zar IS NULL OR basket_value_zar <= 0 THEN 1 ELSE 0 END) AS invalid_basket_values
FROM freshmart.freshmartdataset.transactions_cleaned;

--  CLEANED STOCKOUT DATA VALIDATION
SELECT
    COUNT(*) AS total_stockout_records,
    COUNT(DISTINCT stockout_id) AS unique_stockout_ids,
    SUM(CASE WHEN stockout_id IS NULL THEN 1 ELSE 0 END) AS missing_stockout_ids,
    SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END) AS missing_store_ids,
    SUM(CASE WHEN stockout_date IS NULL THEN 1 ELSE 0 END) AS missing_stockout_dates,
    SUM(CASE WHEN duration_hours IS NULL OR duration_hours <= 0 THEN 1 ELSE 0 END) AS invalid_durations
FROM freshmart.freshmartdataset.stockouts_cleaned;

--  FINAL TABLE RECONCILIATION
SELECT
    (SELECT COUNT(*)
     FROM freshmart.freshmartdataset.transactions) AS original_transactions,

    (SELECT COUNT(*)
     FROM freshmart.freshmartdataset.transactions_cleaned) AS cleaned_transactions,

    (SELECT COUNT(*)
     FROM freshmart.freshmartdataset.freshmart_analysis_table) AS final_analysis_records,

    (SELECT COUNT(DISTINCT transaction_id)
     FROM freshmart.freshmartdataset.freshmart_analysis_table) AS unique_final_transactions,

    (SELECT COUNT(*)
     FROM freshmart.freshmartdataset.stores_cleaned) AS cleaned_stores,

    (SELECT COUNT(*)
     FROM freshmart.freshmartdataset.stockouts_cleaned) AS cleaned_stockout_records;


--  FINAL ANALYSIS TABLE STRUCTURE
DESCRIBE TABLE freshmart.freshmartdataset.freshmart_analysis_table;

--  FINAL DUPLICATE RECORD CHECK
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids,
    COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicate_transaction_records
FROM freshmart.freshmartdataset.freshmart_analysis_table;

--  FINAL TABLE AVAILABILITY CHECK
SHOW TABLES IN freshmart.freshmartdataset;
---Table
SELECT *
FROM freshmart.freshmartdataset.freshmart_analysis_table
ORDER BY transaction_date, transaction_id;






