-- (a) WHERE: SKUs in Pooja & Decor

SELECT *

FROM skus

WHERE category = 'Pooja & Decor';



-- (b) DISTINCT: List of categories

SELECT DISTINCT category

FROM skus;



-- (c) ORDER BY + LIMIT: 3 highest-priced SKUs

SELECT *

FROM skus

ORDER BY unit_price_inr DESC

LIMIT 3;



-- (d) IN: Sweets & Mithai or Pooja & Decor

SELECT *

FROM skus

WHERE category IN ('Sweets & Mithai', 'Pooja & Decor');



-- (e) BETWEEN: Price from 100 to 300 INR inclusive

SELECT *

FROM skus

WHERE unit_price_inr BETWEEN 100 AND 300;



-- (f) LIKE: SKU names containing Box

SELECT *

FROM skus

WHERE sku_name LIKE '%Box%';



-- (g) IS NULL: SKUs without confirmed lead time

SELECT *

FROM skus

WHERE lead_time_days IS NULL;



-- (h) ROUND and alias: Calculate 18% tax

SELECT

    sku_name,

    unit_price_inr,

    ROUND(unit_price_inr * 0.18, 2) AS tax_amount

FROM skus;
