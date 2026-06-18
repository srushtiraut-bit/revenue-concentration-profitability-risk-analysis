-- 01_sanity_check.sql
-- Quick checks on the loaded data before running deeper analysis

-- Row counts per table
SELECT 'Product' AS table_name, COUNT(*) AS row_count FROM Product
UNION ALL
SELECT 'Region', COUNT(*) FROM Region
UNION ALL
SELECT 'Reseller', COUNT(*) FROM Reseller
UNION ALL
SELECT 'Sales', COUNT(*) FROM Sales
UNION ALL
SELECT 'Salesperson', COUNT(*) FROM Salesperson
UNION ALL
SELECT 'Targets', COUNT(*) FROM Targets;

-- Date range covered by sales data
SELECT MIN(OrderDate) AS first_order, MAX(OrderDate) AS last_order
FROM Sales;

-- Check for orphan ProductKeys in Sales not found in Product
SELECT COUNT(*) AS orphan_product_rows
FROM Sales s
LEFT JOIN Product p ON s.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL;

-- Check for orphan ResellerKeys in Sales not found in Reseller
SELECT COUNT(*) AS orphan_reseller_rows
FROM Sales s
LEFT JOIN Reseller r ON s.ResellerKey = r.ResellerKey
WHERE r.ResellerKey IS NULL;

-- Total revenue and profit overall
SELECT
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Sales - Cost), 2) AS total_profit
FROM Sales;