# AI Log --- Zepto Festive Demand Plan

## 1. Initial prompt

**Task:** Draft the Context, Insight, and Recommendation sections of a
decision memo for Zepto's four-week festive stocking plan.

**Context:** Use only these verified results: planned category total
33,656 units; committed category total 33,170 units; net gap 486 units
below plan (1.44%). Category gaps (committed minus planned): Dry Fruits
& Gifting +196 (+3.33%); Pooja & Decor -326 (-4.43%); Snacks & Beverages
+134 (+1.33%); Sweets & Mithai -490 (-4.76%). Stockout incidence:
Festive 22.50%, Regular 6.01%. Focus-SKU top-ups: Ghee 1 L +777; Kaju
Katli 250 g +535; Incense Sticks (6 packs) +429; Cola 2 L +249; Diya Set
(12 pcs) +127; total 2,117. Three focus SKUs are Covered. Hold-back
category average uplift differences range from -3.37% to +2.12%. All
focus-SKU shape flags are OK; no SKU is marked Review.

**Constraints:** Do not recalculate the supplied figures. Do not add
unsupported facts. Keep the first four memo sections within 250 words.
Include actionable recommendations.

**Format:** Use the headings Headline, Context, Insight, and
Recommendation. Use concise business language.

## 2. First-draft review

The first draft was not used as the final memo. Two concrete problems
were identified:

1.  **Unsupported cause:** The draft attributed the higher festive
    stockout incidence to festival promotions. No promotion or
    causal-driver field was supplied, so the cause is unknown.
    -   **Prompt change:** Added the explicit instruction: "Do not infer
        or state causes for stockouts or demand changes. If a cause is
        not in the supplied data, write 'cause unknown.'"
2.  **Vague comparison:** The draft said commitments were "slightly
    below plan" without stating the benchmark, absolute gap, or
    percentage.
    -   **Prompt change:** Added the explicit instruction: "State
        committed units against planned units, include the absolute and
        percentage gap, and name the category-level over/under-plan
        comparisons."

## 3. Revised prompt

**Task:** Revise the Context, Insight, and Recommendation sections of
the decision memo using only the verified results below.

**Context:** Planned category total is 33,656 units; committed category
total is 33,170 units; the net gap is 486 units below plan (1.44%).
Category gaps (committed minus planned): Dry Fruits & Gifting +196
(+3.33%); Pooja & Decor -326 (-4.43%); Snacks & Beverages +134 (+1.33%);
Sweets & Mithai -490 (-4.76%). Stockout incidence is 22.50% in Festive
weeks and 6.01% in Regular weeks. Focus-SKU top-ups are Ghee 1 L +777;
Kaju Katli 250 g +535; Incense Sticks (6 packs) +429; Cola 2 L +249;
Diya Set (12 pcs) +127; total 2,117. Three focus SKUs are Covered.
Hold-back category average uplift differences range from -3.37% to
+2.12%. All focus-SKU shape flags are OK; no SKU is marked Review.

**Constraints:** Do not recalculate figures or invent facts. Explicitly
compare commitments with the planned benchmark using units and
percentages. Do not infer causes; say "cause unknown" where relevant.
Distinguish the hold-back stability check from proof of forecast
accuracy. Do not claim that an OK shape flag proves normality. Keep the
first four sections within 250 words. Each recommendation must begin
with an action verb and name an owner role and due date.

**Format:** Write the four sections under the headings Headline,
Context, Insight, and Recommendation. Add a separate Limitations section
with at least three specific limitations.

## 4. Validation note

-   **Sources:** The verified SQL outputs, `sku_plan.csv`,
    `focus_weeks.csv`, the Python cross-check output, and the completed
    stocking-risk workbook.
-   **AI usage:** AI was used to draft and refine memo wording from
    supplied, already-verified numbers. AI was not used to calculate the
    metrics.
-   **Manual checks performed:** Checked the planned and committed
    category totals against the Category View; checked the five
    focus-SKU top-up values and total against Focus Stats; checked the
    Festive and Regular stockout incidence values; checked that all
    focus-SKU reconciliation flags were Yes and all shape flags were OK.
-   **Changes made:** Removed the unsupported promotion-cause claim;
    replaced "slightly below plan" with the exact unit and percentage
    comparison; added named category gaps, owners, due points, and
    explicit limitations.
-   **Analysis limits:** The dataset is simulated; causal drivers are
    not present; focus-SKU clean-week samples are small;
    normal-distribution coverage is approximate; supplier commitments do
    not confirm physical receipts.
