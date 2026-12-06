-- =========================================================

-- (a) FESTIVE STOCKING PLAN
-- =========================================================


WITH pre_festive AS (

    SELECT

        sku_id,

        AVG(units_sold) AS pre_festive_avg

    FROM weekly_sales

    WHERE week_no
 BETWEEN 25 AND 36

      AND stockout_days = 0

    GROUP BY sku_id
),

festive AS (

    SELECT

        sku_id,

        AVG(units_sold) AS festive_avg

    FROM weekly_sales

    WHERE week_no BETWEEN 37 AND 40

      AND stockout_days = 0

    GROUP BY sku_id

),


sku_uplift AS (

    SELECT

        p.sku_id,

        f.festive_avg / p.pre_festive_avg AS sku_uplift

    FROM pre_festive p

    JOIN festive f

        ON p.sku_id = f.sku_id

),


category_uplift AS (

    SELECT

        s.category,

        AVG(su.sku_uplift) AS category_uplift

    FROM sku_uplift su

    JOIN skus s

        ON su.sku_id = s.sku_id

    GROUP BY s.category

),


current_baseline AS (

    SELECT

        sku_id,

        COUNT(*) AS clean_weeks,

        AVG(units_sold) AS baseline_units

    FROM weekly_sales

    WHERE week_no BETWEEN 77 AND 88

      AND stockout_days = 0

    GROUP BY sku_id

)


SELECT

    s.sku_id,

    s.sku_name,

    s.category,

    cb.clean_weeks,

    ROUND(cb.baseline_units, 2) AS baseline_units,

    ROUND(cu.category_uplift, 4) AS category_uplift,

    ROUND(cb.baseline_units * cu.category_uplift, 0)

        AS planned_weekly_units,

    co.committed_weekly_units

FROM current_baseline cb

JOIN skus s

    ON cb.sku_id = s.sku_id

JOIN category_uplift cu

    ON s.category = cu.category

JOIN committed_orders co

    ON s.sku_id = co.sku_id

ORDER BY s.sku_id;




-- =========================================================

-- (b) FOCUS WEEKS EXPORT

-- =========================================================


WITH festive_totals AS (

    SELECT

        s.sku_id,

        s.sku_name,

        s.category,

        SUM(ws.units_sold) AS festive_units

    FROM weekly_sales ws

    JOIN skus s

        ON ws.sku_id = s.sku_id

    WHERE ws.week_no BETWEEN 37 AND 40

    GROUP BY s.sku_id, s.sku_name, s.category
),

ranked_skus AS (

    SELECT
 
       *,

        ROW_NUMBER() OVER (

            PARTITION BY category

            ORDER BY festive_units DESC, sku_id

        ) AS category_rank

    FROM festive_totals

),


focus_list AS (

    SELECT sku_id

    FROM ranked_skus

    WHERE category_rank <= 2
)


SELECT

    ws.week_no,

    ws.sku_id,

    s.sku_name,

    s.category,

    ws.units_sold

FROM weekly_sales ws

JOIN skus s

    ON ws.sku_id = s.sku_id

JOIN focus_list fl

    ON ws.sku_id = fl.sku_id

WHERE ws.week_no BETWEEN 77 AND 88

  AND ws.stockout_days = 0

ORDER BY ws.sku_id, ws.week_no;




-- =========================================================

-- (c) CATEGORY UPLIFT WITHOUT STOCKOUT FILTER

-- =========================================================


WITH pre_festive_all AS (

    SELECT

        sku_id,

        AVG(units_sold) AS pre_festive_avg

    FROM weekly_sales

    WHERE week_no BETWEEN 25 AND 36

    GROUP BY sku_id
),

festive_all AS (

    SELECT

        sku_id,

        AVG(units_sold) AS festive_avg

    FROM weekly_sales

    WHERE week_no BETWEEN 37 AND 40

    GROUP BY sku_id
),

sku_uplift_all AS (
 
   SELECT

        p.sku_id,

        f.festive_avg / p.pre_festive_avg AS sku_uplift

    FROM pre_festive_all p

    JOIN festive_all f

        ON p.sku_id = f.sku_id

)


SELECT

    s.category,

    ROUND(AVG(sua.sku_uplift), 4)

        AS category_uplift_all_weeks

FROM sku_uplift_all sua

JOIN skus s

    ON sua.sku_id = s.sku_id

GROUP BY s.category

ORDER BY s.category;