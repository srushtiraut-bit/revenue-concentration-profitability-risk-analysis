-- 03_segment_analysis.sql
-- Pareto (80/20) analysis on RESELLERS, ranked by revenue and by profit

-- ===========================================
-- A) Reseller ranking by REVENUE with cumulative %
-- ===========================================
WITH reseller_revenue AS (
    SELECT
        r.ResellerKey,
        r.Reseller,
        r.[Business Type],
        r.[Country-Region],
        ROUND(SUM(s.Sales), 2) AS total_revenue
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey, r.Reseller, r.[Business Type], r.[Country-Region]
),
ranked_revenue AS (
    SELECT
        *,
        SUM(total_revenue) OVER () AS grand_total_revenue,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total_revenue,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM reseller_revenue
)
SELECT
    revenue_rank,
    Reseller,
    [Business Type],
    [Country-Region],
    total_revenue,
    ROUND(100.0 * running_total_revenue / grand_total_revenue, 2) AS cumulative_pct_revenue
FROM ranked_revenue
ORDER BY revenue_rank
LIMIT 30;


-- ===========================================
-- B) Reseller ranking by PROFIT with cumulative %
-- Restricted to resellers with positive total profit (see note in 02_pareto_analysis.sql)
-- ===========================================
WITH reseller_profit AS (
    SELECT
        r.ResellerKey,
        r.Reseller,
        r.[Business Type],
        r.[Country-Region],
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey, r.Reseller, r.[Business Type], r.[Country-Region]
    HAVING SUM(s.Sales - s.Cost) > 0
),
ranked_profit AS (
    SELECT
        *,
        SUM(total_profit) OVER () AS grand_total_profit,
        SUM(total_profit) OVER (ORDER BY total_profit DESC) AS running_total_profit,
        ROW_NUMBER() OVER (ORDER BY total_profit DESC) AS profit_rank
    FROM reseller_profit
)
SELECT
    profit_rank,
    Reseller,
    [Business Type],
    [Country-Region],
    total_profit,
    ROUND(100.0 * running_total_profit / grand_total_profit, 2) AS cumulative_pct_profit
FROM ranked_profit
ORDER BY profit_rank
LIMIT 30;


-- ===========================================
-- C) Summary: how many resellers = 80% of revenue?
-- ===========================================
WITH reseller_revenue AS (
    SELECT r.ResellerKey, ROUND(SUM(s.Sales), 2) AS total_revenue
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey
),
ranked AS (
    SELECT
        ResellerKey,
        total_revenue,
        SUM(total_revenue) OVER () AS grand_total,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS rnk,
        COUNT(*) OVER () AS total_resellers
    FROM reseller_revenue
)
SELECT
    MIN(rnk) AS resellers_needed_for_80pct_revenue,
    MIN(total_resellers) AS total_resellers,
    ROUND(100.0 * MIN(rnk) / MIN(total_resellers), 1) AS pct_of_resellers
FROM ranked
WHERE running_total >= 0.8 * grand_total;


-- ===========================================
-- D) Summary: how many resellers = 80% of PROFIT?
-- ===========================================
WITH reseller_profit AS (
    SELECT r.ResellerKey, ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey
    HAVING SUM(s.Sales - s.Cost) > 0
),
ranked_p AS (
    SELECT
        ResellerKey,
        total_profit,
        SUM(total_profit) OVER () AS grand_total,
        SUM(total_profit) OVER (ORDER BY total_profit DESC) AS running_total,
        ROW_NUMBER() OVER (ORDER BY total_profit DESC) AS rnk,
        COUNT(*) OVER () AS total_profitable_resellers
    FROM reseller_profit
)
SELECT
    MIN(rnk) AS resellers_needed_for_80pct_profit,
    MIN(total_profitable_resellers) AS total_profitable_resellers,
    ROUND(100.0 * MIN(rnk) / MIN(total_profitable_resellers), 1) AS pct_of_profitable_resellers
FROM ranked_p
WHERE running_total >= 0.8 * grand_total;


-- ===========================================
-- E) How many resellers actually lose us money?
-- ===========================================
SELECT
    COUNT(*) AS total_resellers,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS resellers_with_negative_profit,
    ROUND(MIN(profit), 2) AS worst_loss,
    ROUND(MAX(profit), 2) AS best_profit
FROM (
    SELECT r.ResellerKey, SUM(s.Sales - s.Cost) AS profit
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey
);