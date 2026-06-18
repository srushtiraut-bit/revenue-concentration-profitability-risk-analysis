SELECT
    COUNT(*) AS total_products,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS products_with_negative_profit,
    MIN(profit) AS min_profit,
    MAX(profit) AS max_profit
FROM (
    SELECT p.ProductKey, SUM(s.Sales - s.Cost) AS profit
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey
);