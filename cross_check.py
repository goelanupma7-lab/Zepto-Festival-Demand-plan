import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

# Load the database rows
rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold,
       w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")

# Function to get clean sales values for a SKU
def clean_values(rows, sku_id, first_week, last_week):
    values = []
    for row in rows:
        if (row["sku_id"] == sku_id
            and first_week <= row["week_no"] <= last_week
            and row["stockout_days"] == 0):
            values.append(row["units_sold"])
    return values

# Function to calculate the mean
def mean_of(values):
    return sum(values) / len(values) if len(values) > 0 else 0

# Build distinct SKU IDs and category dictionary
sku_ids = []
sku_categories = {}

for row in rows:
    if row["sku_id"] not in sku_ids:
        sku_ids.append(row["sku_id"])
    sku_categories[row["sku_id"]] = row["category"]

sku_ids.sort()

failures = 0
lines = []

# SQL baseline values
sql_baselines = fetch_rows("""
SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88
  AND stockout_days = 0
GROUP BY sku_id
""")

sql_baseline_dict = {}
for item in sql_baselines:
    sql_baseline_dict[item["sku_id"]] = item["b"]

# Cross-check every SKU baseline
for sku_id in sku_ids:
    values = clean_values(rows, sku_id, 77, 88)
    baseline = round(mean_of(values), 2)
    sql_value = sql_baseline_dict.get(sku_id)

    if baseline == sql_value:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1

    lines.append(
        f"SKU {sku_id} | clean weeks {len(values)} | "
        f"baseline {baseline} | SQL {sql_value} | {status}"
    )

# Cross-check stock-out incidence by season
season_counts = {}

for row in rows:
    season = row["season"]

    if season not in season_counts:
        season_counts[season] = {"total": 0, "stockouts": 0}

    season_counts[season]["total"] += 1

    if row["stockout_days"] > 0:
        season_counts[season]["stockouts"] += 1

expected_incidence = {
    "Festive": 22.50,
    "Regular": 6.01
}

for season in ["Festive", "Regular"]:
    total = season_counts[season]["total"]
    stockouts = season_counts[season]["stockouts"]
    incidence_pct = round(stockouts / total * 100, 2)

    if incidence_pct != expected_incidence[season]:
        failures += 1

    lines.append(
        f"{season} | stock-out incidence {incidence_pct}%"
    )

# Calculate Python category uplifts
category_uplifts = {}

for sku_id in sku_ids:
    pre_values = clean_values(rows, sku_id, 25, 36)
    festive_values = clean_values(rows, sku_id, 37, 40)

    if len(pre_values) > 0 and len(festive_values) > 0:
        sku_uplift = mean_of(festive_values) / mean_of(pre_values)
        category = sku_categories[sku_id]

        if category not in category_uplifts:
            category_uplifts[category] = []

        category_uplifts[category].append(sku_uplift)

python_category_uplifts = {}

for category in category_uplifts:
    python_category_uplifts[category] = mean_of(
        category_uplifts[category]
    )

# SQL category uplift values
sql_uplifts = fetch_rows("""
WITH bp AS (
    SELECT sku_id, AVG(units_sold) AS a
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0
    GROUP BY sku_id
),
fp AS (
    SELECT sku_id, AVG(units_sold) AS a
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.category, AVG(fp.a / bp.a) AS u
FROM skus s
JOIN bp ON s.sku_id = bp.sku_id
JOIN fp ON s.sku_id = fp.sku_id
GROUP BY s.category
""")

sql_uplift_dict = {}
for item in sql_uplifts:
    sql_uplift_dict[item["category"]] = item["u"]

# Compare category uplifts
for category in sorted(python_category_uplifts):
    py_value = python_category_uplifts[category]
    sql_value = sql_uplift_dict[category]

    if abs(py_value - sql_value) < 0.0001:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1

    lines.append(
        f"{category} | uplift {py_value:.4f} | "
        f"SQL {sql_value:.4f} | {status}"
    )

# Final report
if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))
