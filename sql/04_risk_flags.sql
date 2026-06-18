-- 04_risk_flags.sql
-- Classifies products and resellers into risk tiers based on profit contribution:
--   Star        = profitable, within top 80% cumulative profit (the "vital few")
--   Core        = profitable, in the bottom 20% of cumulative profit (steady, not standout)
--   Low-Profit  = profitable but margin is thin (profit < 5% of revenue)
--   Loss-Making = negative profit (actively losing money)

-- ===========================================
-- A) Product risk classification
-- ===========================================
WITH product_totals AS (
    SELECT
        p.ProductKey,
        p.Product,
        p.Category,
        ROUND(SUM(s.Sales), 2) AS total_revenue,
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey, p.Product, p.Category
),
ranked AS (
    SELECT
        *,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END) OVER () AS grand_total_profit,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END)
            OVER (ORDER BY total_profit DESC) AS running_total_profit
    FROM product_totals
),
classified AS (
    SELECT
        *,
        CASE
            WHEN total_profit < 0 THEN 'Loss-Making'
            WHEN total_profit = 0 THEN 'Loss-Making'
            WHEN total_revenue > 0 AND (total_profit * 1.0 / total_revenue) < 0.05 THEN 'Low-Profit'
            WHEN running_total_profit <= 0.8 * grand_total_profit THEN 'Star'
            ELSE 'Core'
        END AS risk_tier
    FROM ranked
)
SELECT
    risk_tier,
    COUNT(*) AS product_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM product_totals), 1) AS pct_of_products,
    ROUND(SUM(total_revenue), 2) AS tier_total_revenue,
    ROUND(SUM(total_profit), 2) AS tier_total_profit
FROM classified
GROUP BY risk_tier
ORDER BY tier_total_profit DESC;


-- ===========================================
-- B) Reseller risk classification (same logic)
-- ===========================================
WITH reseller_totals AS (
    SELECT
        r.ResellerKey,
        r.Reseller,
        r.[Business Type],
        ROUND(SUM(s.Sales), 2) AS total_revenue,
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey, r.Reseller, r.[Business Type]
),
ranked AS (
    SELECT
        *,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END) OVER () AS grand_total_profit,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END)
            OVER (ORDER BY total_profit DESC) AS running_total_profit
    FROM reseller_totals
),
classified AS (
    SELECT
        *,
        CASE
            WHEN total_profit < 0 THEN 'Loss-Making'
            WHEN total_profit = 0 THEN 'Loss-Making'
            WHEN total_revenue > 0 AND (total_profit * 1.0 / total_revenue) < 0.05 THEN 'Low-Profit'
            WHEN running_total_profit <= 0.8 * grand_total_profit THEN 'Star'
            ELSE 'Core'
        END AS risk_tier
    FROM ranked
)
SELECT
    risk_tier,
    COUNT(*) AS reseller_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM reseller_totals), 1) AS pct_of_resellers,
    ROUND(SUM(total_revenue), 2) AS tier_total_revenue,
    ROUND(SUM(total_profit), 2) AS tier_total_profit
FROM classified
GROUP BY risk_tier
ORDER BY tier_total_profit DESC;


-- ===========================================
-- C) Detailed product list with risk tier (for Power BI import)
-- ===========================================
WITH product_totals AS (
    SELECT
        p.ProductKey,
        p.Product,
        p.Category,
        p.Subcategory,
        ROUND(SUM(s.Sales), 2) AS total_revenue,
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey, p.Product, p.Category, p.Subcategory
),
ranked AS (
    SELECT
        *,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END) OVER () AS grand_total_profit,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END)
            OVER (ORDER BY total_profit DESC) AS running_total_profit
    FROM product_totals
)
SELECT
    ProductKey,
    Product,
    Category,
    Subcategory,
    total_revenue,
    total_profit,
    CASE
        WHEN total_profit < 0 THEN 'Loss-Making'
        WHEN total_profit = 0 THEN 'Loss-Making'
        WHEN total_revenue > 0 AND (total_profit * 1.0 / total_revenue) < 0.05 THEN 'Low-Profit'
        WHEN running_total_profit <= 0.8 * grand_total_profit THEN 'Star'
        ELSE 'Core'
    END AS risk_tier
FROM ranked
ORDER BY total_profit DESC;