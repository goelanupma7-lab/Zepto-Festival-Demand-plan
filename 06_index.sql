-- Query plan BEFORE creating the index

EXPLAIN QUERY PLAN

SELECT *

FROM weekly_sales

WHERE sku_id = 13;



-- Create index on sku_id

CREATE INDEX idx_ws_sku

ON weekly_sales(sku_id);



-- Query plan AFTER creating the index

EXPLAIN QUERY PLAN

SELECT *

FROM weekly_sales

WHERE sku_id = 13;



-- Explanation:

-- sku_id is suitable for indexing because it is frequently used

-- to filter weekly_sales and join it with the skus table.