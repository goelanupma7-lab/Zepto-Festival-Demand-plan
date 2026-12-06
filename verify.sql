-- Database verification results:

-- skus: 21

-- calendar_weeks: 92

-- weekly_sales: 1760

-- committed_orders: 20

-- Festive weeks: 8

-- Regular weeks: 84



SELECT COUNT(*)FROM skus;

SELECT COUNT(*) FROM calendar_weeks;

SELECT COUNT(*) FROM weekly_sales;

SELECT COUNT(*) FROM committed_orders;



SELECT season, COUNT(*) AS week_count

FROM calendar_weeks

GROUP BY season;