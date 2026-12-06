-- Hold-back validation:

-- Compare clean-week baseline (weeks 73–84)

-- against actual average sales (weeks 85–88).



WITH sku_baseline AS (

    SELECT

        sku_id,

        AVG(units_sold) AS baseline_units

    FROM weekly_sales

    WHERE week_no BETWEEN 73 AND 84

      AND stockout_days = 0

    GROUP BY sku_id

),


sku_actual AS (

    SELECT

        sku_id,

        AVG(units_sold) AS actual_units

    FROM weekly_sales

    WHERE week_no BETWEEN 85 AND 88

    GROUP BY sku_id

),


sku_gaps AS (

    SELECT

        s.sku_id,

        s.category,

        (sa.actual_units - sb.baseline_units) * 100.0

            / sb.baseline_units AS gap_pct

    FROM skus s

    JOIN sku_baseline sb

        ON s.sku_id = sb.sku_id

    JOIN sku_actual sa

        ON s.sku_id = sa.sku_id
)


SELECT

    category,

    COUNT(*) AS sku_count,

    ROUND(AVG(gap_pct), 2) AS avg_gap_pct

FROM sku_gaps

GROUP BY category

ORDER BY category;