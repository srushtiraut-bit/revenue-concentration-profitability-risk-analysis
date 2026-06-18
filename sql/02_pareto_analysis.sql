-- 02_pareto_analysis.sql
-- Pareto (80/20) analysis on PRODUCTS, ranked by revenue and by profit

-- ===========================================
-- A) Product ranking by REVENUE with cumulative %
-- ===========================================
WITH product_revenue AS (
    SELECT
        p.ProductKey,
        p.Product,
        p.Category,
        p.Subcategory,
        ROUND(SUM(s.Sales), 2) AS total_revenue
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey, p.Product, p.Category, p.Subcategory
),
ranked_revenue AS (
    SELECT
        *,
        SUM(total_revenue) OVER () AS grand_total_revenue,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total_revenue,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM product_revenue
)
SELECT
    revenue_rank,
    Product,
    Category,
    Subcategory,
    total_revenue,
    ROUND(100.0 * running_total_revenue / grand_total_revenue, 2) AS cumulative_pct_revenue
FROM ranked_revenue
ORDER BY revenue_rank
LIMIT 30;


-- ===========================================
-- B) Product ranking by PROFIT with cumulative %
-- ===========================================
-- ===========================================
-- B) Product ranking by PROFIT with cumulative %
-- Note: restricted to profitable products only (total_profit > 0).
-- Loss-making products are excluded here because cumulative % of a
-- positive total breaks down once negative contributors are mixed in
-- (running total can temporarily exceed 100% before settling back down).
-- ===========================================
WITH product_profit AS (
    SELECT
        p.ProductKey,
        p.Product,
        p.Category,
        p.Subcategory,
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey, p.Product, p.Category, p.Subcategory
    HAVING SUM(s.Sales - s.Cost) > 0
),
ranked_profit AS (
    SELECT
        *,
        SUM(total_profit) OVER () AS grand_total_profit,
        SUM(total_profit) OVER (ORDER BY total_profit DESC) AS running_total_profit,
        ROW_NUMBER() OVER (ORDER BY total_profit DESC) AS profit_rank
    FROM product_profit
)
SELECT
    profit_rank,
    Product,
    Category,
    Subcategory,
    total_profit,
    ROUND(100.0 * running_total_profit / grand_total_profit, 2) AS cumulative_pct_profit
FROM ranked_profit
ORDER BY profit_rank
LIMIT 30;


-- ===========================================
-- C) Summary: how many products = 80% of revenue?
-- ===========================================
WITH product_revenue AS (
    SELECT p.ProductKey, ROUND(SUM(s.Sales), 2) AS total_revenue
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey
),
ranked AS (
    SELECT
        ProductKey,
        total_revenue,
        SUM(total_revenue) OVER () AS grand_total,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS rnk,
        COUNT(*) OVER () AS total_products
    FROM product_revenue
)
SELECT
    MIN(rnk) AS products_needed_for_80pct_revenue,
    MIN(total_products) AS total_products,
    ROUND(100.0 * MIN(rnk) / MIN(total_products), 1) AS pct_of_products
FROM ranked
WHERE running_total >= 0.8 * grand_total;

-- ===========================================
-- D) Summary: how many products = 80% of PROFIT?
-- Restricted to profitable products only, same reasoning as Part B.
-- ===========================================
WITH product_profit AS (
    SELECT p.ProductKey, ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey
    HAVING SUM(s.Sales - s.Cost) > 0
),
ranked_p AS (
    SELECT
        ProductKey,
        total_profit,
        SUM(total_profit) OVER () AS grand_total,
        SUM(total_profit) OVER (ORDER BY total_profit DESC) AS running_total,
        ROW_NUMBER() OVER (ORDER BY total_profit DESC) AS rnk,
        COUNT(*) OVER () AS total_profitable_products
    FROM product_profit
)
SELECT
    MIN(rnk) AS products_needed_for_80pct_profit,
    MIN(total_profitable_products) AS total_profitable_products,
    ROUND(100.0 * MIN(rnk) / MIN(total_profitable_products), 1) AS pct_of_profitable_products
FROM ranked_p
WHERE running_total >= 0.8 * grand_total;