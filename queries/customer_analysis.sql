-- Customer Analysis Queries
-- Advanced customer segmentation and behavior analysis

-- 1. Customer Segmentation Analysis
SELECT 
    customer_segment,
    COUNT(*) as customer_count,
    AVG(DATEDIFF(CURDATE(), registration_date)) as avg_days_since_registration,
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers) as segment_percentage
FROM customers
GROUP BY customer_segment
ORDER BY customer_count DESC;

-- 2. Customer Purchase Behavior
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.customer_segment,
    r.region_name,
    COUNT(s.sale_id) as total_purchases,
    SUM(s.total_amount) as total_spent,
    AVG(s.total_amount) as avg_order_value,
    MIN(s.sale_date) as first_purchase_date,
    MAX(s.sale_date) as last_purchase_date,
    DATEDIFF(MAX(s.sale_date), MIN(s.sale_date)) as customer_lifespan_days,
    SUM(s.quantity) as total_items_purchased
FROM customers c
JOIN sales s ON c.customer_id = s.customer_id
JOIN regions r ON c.region_id = r.region_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_segment, r.region_name
ORDER BY total_spent DESC;

-- 3. Customer Retention Analysis
WITH customer_monthly_purchases AS (
    SELECT 
        c.customer_id,
        DATE_FORMAT(s.sale_date, '%Y-%m') as purchase_month,
        SUM(s.total_amount) as monthly_spend
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    GROUP BY c.customer_id, DATE_FORMAT(s.sale_date, '%Y-%m')
),
customer_purchase_frequency AS (
    SELECT 
        customer_id,
        COUNT(DISTINCT purchase_month) as active_months,
        MIN(purchase_month) as first_month,
        MAX(purchase_month) as last_month
    FROM customer_monthly_purchases
    GROUP BY customer_id
)
SELECT 
    cpf.active_months,
    COUNT(*) as customer_count,
    AVG(total_customer_spend.total_spent) as avg_total_spent,
    COUNT(*) * 100.0 / (SELECT COUNT(DISTINCT customer_id) FROM sales) as percentage_of_customers
FROM customer_purchase_frequency cpf
JOIN (
    SELECT customer_id, SUM(total_amount) as total_spent
    FROM sales
    GROUP BY customer_id
) total_customer_spend ON cpf.customer_id = total_customer_spend.customer_id
GROUP BY cpf.active_months
ORDER BY cpf.active_months DESC;

-- 4. Customer Geographic Distribution
SELECT 
    r.continent,
    r.country,
    r.region_name,
    COUNT(c.customer_id) as customer_count,
    COUNT(c.customer_id) * 100.0 / (SELECT COUNT(*) FROM customers) as percentage_of_customers,
    AVG(customer_spend.total_spent) as avg_customer_value
FROM regions r
JOIN customers c ON r.region_id = c.region_id
LEFT JOIN (
    SELECT customer_id, SUM(total_amount) as total_spent
    FROM sales
    GROUP BY customer_id
) customer_spend ON c.customer_id = customer_spend.customer_id
GROUP BY r.continent, r.country, r.region_name
ORDER BY customer_count DESC;

-- 5. High-Value Customer Identification
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.customer_segment,
    r.region_name,
    customer_metrics.total_spent,
    customer_metrics.total_orders,
    customer_metrics.avg_order_value,
    customer_metrics.days_since_last_purchase,
    CASE 
        WHEN customer_metrics.total_spent >= 500 AND customer_metrics.days_since_last_purchase <= 30 THEN 'High Value Active'
        WHEN customer_metrics.total_spent >= 500 AND customer_metrics.days_since_last_purchase > 30 THEN 'High Value At Risk'
        WHEN customer_metrics.total_spent >= 200 AND customer_metrics.days_since_last_purchase <= 30 THEN 'Medium Value Active'
        WHEN customer_metrics.total_spent >= 200 AND customer_metrics.days_since_last_purchase > 30 THEN 'Medium Value At Risk'
        ELSE 'Low Value'
    END as value_status
FROM customers c
JOIN regions r ON c.region_id = r.region_id
JOIN (
    SELECT 
        customer_id,
        SUM(total_amount) as total_spent,
        COUNT(*) as total_orders,
        AVG(total_amount) as avg_order_value,
        DATEDIFF(CURDATE(), MAX(sale_date)) as days_since_last_purchase
    FROM sales
    GROUP BY customer_id
) customer_metrics ON c.customer_id = customer_metrics.customer_id
ORDER BY customer_metrics.total_spent DESC;

-- 6. Customer Product Preferences
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    pc.category_name as preferred_category,
    category_stats.purchases_in_category,
    category_stats.total_spent_in_category,
    category_stats.category_percentage
FROM customers c
JOIN (
    SELECT 
        s.customer_id,
        pc.category_id,
        pc.category_name,
        COUNT(*) as purchases_in_category,
        SUM(s.total_amount) as total_spent_in_category,
        COUNT(*) * 100.0 / customer_totals.total_purchases as category_percentage,
        ROW_NUMBER() OVER (PARTITION BY s.customer_id ORDER BY COUNT(*) DESC) as category_rank
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    JOIN product_categories pc ON p.category_id = pc.category_id
    JOIN (
        SELECT customer_id, COUNT(*) as total_purchases
        FROM sales
        GROUP BY customer_id
    ) customer_totals ON s.customer_id = customer_totals.customer_id
    GROUP BY s.customer_id, pc.category_id, pc.category_name, customer_totals.total_purchases
) category_stats ON c.customer_id = category_stats.customer_id
JOIN product_categories pc ON category_stats.category_id = pc.category_id
WHERE category_stats.category_rank = 1
ORDER BY category_stats.total_spent_in_category DESC;

-- 7. Customer Churn Risk Analysis
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.customer_segment,
    r.region_name,
    churn_metrics.days_since_last_purchase,
    churn_metrics.total_orders,
    churn_metrics.total_spent,
    churn_metrics.avg_days_between_orders,
    CASE 
        WHEN churn_metrics.days_since_last_purchase > 90 THEN 'High Risk'
        WHEN churn_metrics.days_since_last_purchase > 60 THEN 'Medium Risk'
        WHEN churn_metrics.days_since_last_purchase > 30 THEN 'Low Risk'
        ELSE 'Active'
    END as churn_risk_level
FROM customers c
JOIN regions r ON c.region_id = r.region_id
JOIN (
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(total_amount) as total_spent,
        DATEDIFF(CURDATE(), MAX(sale_date)) as days_since_last_purchase,
        DATEDIFF(MAX(sale_date), MIN(sale_date)) / NULLIF(COUNT(*) - 1, 0) as avg_days_between_orders
    FROM sales
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) churn_metrics ON c.customer_id = churn_metrics.customer_id
ORDER BY churn_metrics.days_since_last_purchase DESC;

-- 8. Customer Acquisition Cost by Channel (assuming registration source)
SELECT 
    r.region_name,
    c.customer_segment,
    COUNT(*) as customers_acquired,
    AVG(customer_value.total_spent) as avg_customer_value,
    -- Assuming marketing spend allocation
    CASE r.region_name
        WHEN 'North America East' THEN 15000
        WHEN 'North America West' THEN 12000
        WHEN 'Europe Central' THEN 18000
        WHEN 'Europe West' THEN 16000
        ELSE 10000
    END as estimated_acquisition_cost,
    (CASE r.region_name
        WHEN 'North America East' THEN 15000
        WHEN 'North America West' THEN 12000
        WHEN 'Europe Central' THEN 18000
        WHEN 'Europe West' THEN 16000
        ELSE 10000
    END / COUNT(*)) as cost_per_acquisition
FROM customers c
JOIN regions r ON c.region_id = r.region_id
LEFT JOIN (
    SELECT customer_id, SUM(total_amount) as total_spent
    FROM sales
    GROUP BY customer_id
) customer_value ON c.customer_id = customer_value.customer_id
WHERE c.registration_date >= '2023-01-01'
GROUP BY r.region_name, c.customer_segment
ORDER BY cost_per_acquisition;

-- 9. Customer Cohort Analysis (Monthly Cohorts)
WITH customer_cohorts AS (
    SELECT 
        customer_id,
        DATE_FORMAT(registration_date, '%Y-%m') as cohort_month
    FROM customers
),
customer_orders AS (
    SELECT 
        s.customer_id,
        DATE_FORMAT(s.sale_date, '%Y-%m') as order_month,
        SUM(s.total_amount) as monthly_revenue
    FROM sales s
    GROUP BY s.customer_id, DATE_FORMAT(s.sale_date, '%Y-%m')
)
SELECT 
    cc.cohort_month,
    co.order_month,
    COUNT(DISTINCT cc.customer_id) as cohort_size,
    COUNT(DISTINCT co.customer_id) as active_customers,
    COUNT(DISTINCT co.customer_id) * 100.0 / COUNT(DISTINCT cc.customer_id) as retention_rate,
    AVG(co.monthly_revenue) as avg_revenue_per_customer
FROM customer_cohorts cc
LEFT JOIN customer_orders co ON cc.customer_id = co.customer_id
WHERE cc.cohort_month >= '2023-01'
GROUP BY cc.cohort_month, co.order_month
ORDER BY cc.cohort_month, co.order_month;

-- 10. Customer Satisfaction Proxy (based on repeat purchases and order frequency)
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.customer_segment,
    satisfaction_metrics.total_orders,
    satisfaction_metrics.avg_order_value,
    satisfaction_metrics.purchase_frequency_score,
    satisfaction_metrics.loyalty_score,
    CASE 
        WHEN satisfaction_metrics.loyalty_score >= 80 THEN 'Highly Satisfied'
        WHEN satisfaction_metrics.loyalty_score >= 60 THEN 'Satisfied'
        WHEN satisfaction_metrics.loyalty_score >= 40 THEN 'Neutral'
        ELSE 'At Risk'
    END as satisfaction_level
FROM customers c
JOIN (
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        AVG(total_amount) as avg_order_value,
        -- Purchase frequency score (more frequent = higher score)
        CASE 
            WHEN COUNT(*) >= 5 THEN 30
            WHEN COUNT(*) >= 3 THEN 20
            WHEN COUNT(*) >= 2 THEN 15
            ELSE 10
        END as purchase_frequency_score,
        -- Loyalty score based on multiple factors
        CASE 
            WHEN COUNT(*) >= 5 THEN 30
            WHEN COUNT(*) >= 3 THEN 20
            WHEN COUNT(*) >= 2 THEN 15
            ELSE 10
        END +
        CASE 
            WHEN AVG(total_amount) >= 100 THEN 25
            WHEN AVG(total_amount) >= 50 THEN 20
            WHEN AVG(total_amount) >= 25 THEN 15
            ELSE 10
        END +
        CASE 
            WHEN DATEDIFF(CURDATE(), MAX(sale_date)) <= 30 THEN 25
            WHEN DATEDIFF(CURDATE(), MAX(sale_date)) <= 60 THEN 20
            WHEN DATEDIFF(CURDATE(), MAX(sale_date)) <= 90 THEN 15
            ELSE 5
        END as loyalty_score
    FROM sales
    GROUP BY customer_id
) satisfaction_metrics ON c.customer_id = satisfaction_metrics.customer_id
ORDER BY satisfaction_metrics.loyalty_score DESC;
