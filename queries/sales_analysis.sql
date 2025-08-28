-- Sales Analysis Queries
-- Comprehensive SQL queries for sales performance analysis

-- 1. Monthly Sales Trends
SELECT 
    DATE_FORMAT(sale_date, '%Y-%m') as month,
    COUNT(*) as total_transactions,
    SUM(quantity) as total_units_sold,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_transaction_value,
    SUM(total_amount * (discount_percent/100)) as total_discounts_given
FROM sales 
WHERE sale_date >= '2023-01-01'
GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
ORDER BY month;

-- 2. Top Performing Products
SELECT 
    p.product_name,
    pc.category_name,
    COUNT(s.sale_id) as total_sales,
    SUM(s.quantity) as total_units_sold,
    SUM(s.total_amount) as total_revenue,
    AVG(s.total_amount) as avg_sale_value,
    SUM(s.quantity * (s.unit_price - p.cost_price)) as total_profit
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN product_categories pc ON p.category_id = pc.category_id
GROUP BY p.product_id, p.product_name, pc.category_name
ORDER BY total_revenue DESC
LIMIT 10;

-- 3. Sales Performance by Region
SELECT 
    r.region_name,
    r.country,
    COUNT(DISTINCT s.customer_id) as unique_customers,
    COUNT(s.sale_id) as total_transactions,
    SUM(s.total_amount) as total_revenue,
    AVG(s.total_amount) as avg_transaction_value,
    SUM(s.quantity) as total_units_sold
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN regions r ON c.region_id = r.region_id
GROUP BY r.region_id, r.region_name, r.country
ORDER BY total_revenue DESC;

-- 4. Customer Lifetime Value Analysis
SELECT 
    customer_segment,
    COUNT(DISTINCT c.customer_id) as customer_count,
    AVG(customer_stats.total_spent) as avg_lifetime_value,
    AVG(customer_stats.total_orders) as avg_orders_per_customer,
    AVG(customer_stats.avg_order_value) as avg_order_value,
    SUM(customer_stats.total_spent) as segment_total_revenue
FROM customers c
JOIN (
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(total_amount) as total_spent,
        AVG(total_amount) as avg_order_value,
        MIN(sale_date) as first_purchase,
        MAX(sale_date) as last_purchase
    FROM sales
    GROUP BY customer_id
) customer_stats ON c.customer_id = customer_stats.customer_id
GROUP BY customer_segment
ORDER BY avg_lifetime_value DESC;

-- 5. Sales Rep Performance
SELECT 
    CONCAT(sr.first_name, ' ', sr.last_name) as sales_rep_name,
    r.region_name,
    COUNT(s.sale_id) as total_sales,
    SUM(s.total_amount) as total_revenue,
    AVG(s.total_amount) as avg_sale_value,
    SUM(s.total_amount * sr.commission_rate) as total_commission_earned,
    COUNT(DISTINCT s.customer_id) as unique_customers_served
FROM sales s
JOIN sales_reps sr ON s.sales_rep_id = sr.sales_rep_id
JOIN regions r ON sr.region_id = r.region_id
GROUP BY sr.sales_rep_id, sr.first_name, sr.last_name, r.region_name
ORDER BY total_revenue DESC;

-- 6. Seasonal Sales Patterns
SELECT 
    QUARTER(sale_date) as quarter,
    MONTH(sale_date) as month,
    MONTHNAME(sale_date) as month_name,
    COUNT(*) as total_transactions,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_transaction_value
FROM sales 
WHERE YEAR(sale_date) = 2023
GROUP BY QUARTER(sale_date), MONTH(sale_date), MONTHNAME(sale_date)
ORDER BY quarter, month;

-- 7. Product Category Performance
SELECT 
    pc.category_name,
    COUNT(DISTINCT p.product_id) as products_in_category,
    COUNT(s.sale_id) as total_sales,
    SUM(s.quantity) as total_units_sold,
    SUM(s.total_amount) as total_revenue,
    AVG(s.total_amount) as avg_sale_value,
    SUM(s.quantity * (p.unit_price - p.cost_price)) as category_profit,
    (SUM(s.quantity * (p.unit_price - p.cost_price)) / SUM(s.total_amount)) * 100 as profit_margin_percent
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN product_categories pc ON p.category_id = pc.category_id
GROUP BY pc.category_id, pc.category_name
ORDER BY total_revenue DESC;

-- 8. Customer Acquisition by Month
SELECT 
    DATE_FORMAT(registration_date, '%Y-%m') as registration_month,
    COUNT(*) as new_customers,
    customer_segment,
    r.region_name
FROM customers c
JOIN regions r ON c.region_id = r.region_id
WHERE registration_date >= '2023-01-01'
GROUP BY DATE_FORMAT(registration_date, '%Y-%m'), customer_segment, r.region_name
ORDER BY registration_month, customer_segment;

-- 9. Discount Impact Analysis
SELECT 
    CASE 
        WHEN discount_percent = 0 THEN 'No Discount'
        WHEN discount_percent <= 10 THEN 'Low Discount (1-10%)'
        WHEN discount_percent <= 20 THEN 'Medium Discount (11-20%)'
        ELSE 'High Discount (>20%)'
    END as discount_category,
    COUNT(*) as transaction_count,
    AVG(quantity) as avg_quantity,
    AVG(total_amount) as avg_transaction_value,
    SUM(total_amount) as total_revenue,
    AVG(discount_percent) as avg_discount_percent
FROM sales
GROUP BY 
    CASE 
        WHEN discount_percent = 0 THEN 'No Discount'
        WHEN discount_percent <= 10 THEN 'Low Discount (1-10%)'
        WHEN discount_percent <= 20 THEN 'Medium Discount (11-20%)'
        ELSE 'High Discount (>20%)'
    END
ORDER BY avg_transaction_value DESC;

-- 10. Revenue Growth Rate
SELECT 
    current_month.month,
    current_month.revenue as current_revenue,
    previous_month.revenue as previous_revenue,
    ((current_month.revenue - previous_month.revenue) / previous_month.revenue) * 100 as growth_rate_percent
FROM (
    SELECT 
        DATE_FORMAT(sale_date, '%Y-%m') as month,
        SUM(total_amount) as revenue
    FROM sales 
    GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
) current_month
LEFT JOIN (
    SELECT 
        DATE_FORMAT(DATE_ADD(STR_TO_DATE(CONCAT(DATE_FORMAT(sale_date, '%Y-%m'), '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH), '%Y-%m') as month,
        SUM(total_amount) as revenue
    FROM sales 
    GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
) previous_month ON current_month.month = previous_month.month
WHERE previous_month.revenue IS NOT NULL
ORDER BY current_month.month;
