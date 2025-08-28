-- Market Analysis Database Setup Script
-- Run this script to create the complete database structure and populate with sample data
-- Compatible with MySQL, PostgreSQL (with minor adjustments), and SQL Server

-- =============================================================================
-- DATABASE SETUP
-- =============================================================================

-- Uncomment the following lines if you need to create a new database
-- CREATE DATABASE market_analysis;
-- USE market_analysis; -- For MySQL
-- \c market_analysis; -- For PostgreSQL

-- =============================================================================
-- DROP EXISTING TABLES (if they exist) - Uncomment if needed for clean setup
-- =============================================================================

-- DROP TABLE IF EXISTS campaign_performance;
-- DROP TABLE IF EXISTS marketing_campaigns;
-- DROP TABLE IF EXISTS sales;
-- DROP TABLE IF EXISTS sales_reps;
-- DROP TABLE IF EXISTS customers;
-- DROP TABLE IF EXISTS products;
-- DROP TABLE IF EXISTS product_categories;
-- DROP TABLE IF EXISTS regions;

-- =============================================================================
-- CREATE TABLES
-- =============================================================================

-- Regions table
CREATE TABLE regions (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    continent VARCHAR(30) NOT NULL
);

-- Product categories table
CREATE TABLE product_categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    description TEXT
);

-- Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    unit_price DECIMAL(10,2) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    launch_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (category_id) REFERENCES product_categories(category_id)
);

-- Sales representatives table
CREATE TABLE sales_reps (
    sales_rep_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    hire_date DATE NOT NULL,
    region_id INT,
    commission_rate DECIMAL(5,4) DEFAULT 0.05,
    FOREIGN KEY (region_id) REFERENCES regions(region_id)
);

-- Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    registration_date DATE NOT NULL,
    region_id INT,
    customer_segment VARCHAR(20) DEFAULT 'Standard',
    FOREIGN KEY (region_id) REFERENCES regions(region_id)
);

-- Sales table
CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    sale_date DATE NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_percent DECIMAL(5,2) DEFAULT 0,
    total_amount DECIMAL(12,2) NOT NULL,
    sales_rep_id INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (sales_rep_id) REFERENCES sales_reps(sales_rep_id)
);

-- Marketing campaigns table
CREATE TABLE marketing_campaigns (
    campaign_id INT PRIMARY KEY,
    campaign_name VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    budget DECIMAL(12,2),
    campaign_type VARCHAR(50),
    target_region_id INT,
    FOREIGN KEY (target_region_id) REFERENCES regions(region_id)
);

-- Campaign performance table
CREATE TABLE campaign_performance (
    performance_id INT PRIMARY KEY,
    campaign_id INT,
    metric_date DATE NOT NULL,
    impressions INT DEFAULT 0,
    clicks INT DEFAULT 0,
    conversions INT DEFAULT 0,
    cost DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (campaign_id) REFERENCES marketing_campaigns(campaign_id)
);

-- =============================================================================
-- CREATE INDEXES FOR PERFORMANCE
-- =============================================================================

CREATE INDEX idx_sales_date ON sales(sale_date);
CREATE INDEX idx_sales_customer ON sales(customer_id);
CREATE INDEX idx_sales_product ON sales(product_id);
CREATE INDEX idx_sales_rep ON sales(sales_rep_id);
CREATE INDEX idx_customers_region ON customers(region_id);
CREATE INDEX idx_customers_segment ON customers(customer_segment);
CREATE INDEX idx_customers_registration ON customers(registration_date);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_campaign_performance_date ON campaign_performance(metric_date);
CREATE INDEX idx_campaign_performance_campaign ON campaign_performance(campaign_id);

-- =============================================================================
-- INSERT SAMPLE DATA
-- =============================================================================

-- Insert regions
INSERT INTO regions (region_id, region_name, country, continent) VALUES
(1, 'North America East', 'United States', 'North America'),
(2, 'North America West', 'United States', 'North America'),
(3, 'Europe Central', 'Germany', 'Europe'),
(4, 'Europe West', 'United Kingdom', 'Europe'),
(5, 'Asia Pacific', 'Japan', 'Asia'),
(6, 'Latin America', 'Brazil', 'South America'),
(7, 'Middle East', 'UAE', 'Asia'),
(8, 'Australia', 'Australia', 'Oceania');

-- Insert product categories
INSERT INTO product_categories (category_id, category_name, description) VALUES
(1, 'Electronics', 'Consumer electronics and gadgets'),
(2, 'Clothing', 'Apparel and fashion items'),
(3, 'Home & Garden', 'Home improvement and garden supplies'),
(4, 'Sports & Outdoors', 'Sports equipment and outdoor gear'),
(5, 'Books & Media', 'Books, movies, and digital media'),
(6, 'Health & Beauty', 'Personal care and wellness products');

-- Insert products
INSERT INTO products (product_id, product_name, category_id, unit_price, cost_price, launch_date, is_active) VALUES
(1, 'Wireless Bluetooth Headphones', 1, 79.99, 35.00, '2023-01-15', TRUE),
(2, 'Smartphone Case Premium', 1, 24.99, 8.50, '2023-02-01', TRUE),
(3, 'Cotton T-Shirt Classic', 2, 19.99, 7.25, '2023-01-10', TRUE),
(4, 'Denim Jeans Slim Fit', 2, 59.99, 22.00, '2023-01-20', TRUE),
(5, 'LED Desk Lamp', 3, 34.99, 15.75, '2023-03-01', TRUE),
(6, 'Garden Tool Set', 3, 89.99, 42.50, '2023-02-15', TRUE),
(7, 'Running Shoes Pro', 4, 129.99, 58.00, '2023-01-05', TRUE),
(8, 'Yoga Mat Premium', 4, 39.99, 18.25, '2023-02-10', TRUE),
(9, 'Programming Book Advanced', 5, 49.99, 20.00, '2023-01-25', TRUE),
(10, 'Moisturizer Anti-Aging', 6, 29.99, 12.50, '2023-02-20', TRUE),
(11, '4K Webcam', 1, 149.99, 68.00, '2023-03-10', TRUE),
(12, 'Winter Jacket Waterproof', 2, 199.99, 85.00, '2023-01-30', TRUE);

-- Insert sales representatives
INSERT INTO sales_reps (sales_rep_id, first_name, last_name, email, hire_date, region_id, commission_rate) VALUES
(1, 'John', 'Smith', 'john.smith@company.com', '2022-01-15', 1, 0.06),
(2, 'Sarah', 'Johnson', 'sarah.johnson@company.com', '2022-02-01', 1, 0.055),
(3, 'Michael', 'Brown', 'michael.brown@company.com', '2022-01-20', 2, 0.05),
(4, 'Emma', 'Davis', 'emma.davis@company.com', '2022-03-10', 3, 0.065),
(5, 'James', 'Wilson', 'james.wilson@company.com', '2022-02-15', 4, 0.055),
(6, 'Lisa', 'Anderson', 'lisa.anderson@company.com', '2022-01-05', 5, 0.07),
(7, 'David', 'Martinez', 'david.martinez@company.com', '2022-04-01', 6, 0.06),
(8, 'Sophie', 'Taylor', 'sophie.taylor@company.com', '2022-03-20', 7, 0.065);

-- Insert customers
INSERT INTO customers (customer_id, first_name, last_name, email, phone, registration_date, region_id, customer_segment) VALUES
(1, 'Alice', 'Cooper', 'alice.cooper@email.com', '+1-555-0101', '2023-01-10', 1, 'Premium'),
(2, 'Bob', 'Williams', 'bob.williams@email.com', '+1-555-0102', '2023-01-15', 1, 'Standard'),
(3, 'Carol', 'Miller', 'carol.miller@email.com', '+1-555-0103', '2023-01-20', 2, 'Premium'),
(4, 'Daniel', 'Garcia', 'daniel.garcia@email.com', '+1-555-0104', '2023-01-25', 2, 'Standard'),
(5, 'Eva', 'Rodriguez', 'eva.rodriguez@email.com', '+49-555-0105', '2023-02-01', 3, 'VIP'),
(6, 'Frank', 'Lopez', 'frank.lopez@email.com', '+44-555-0106', '2023-02-05', 4, 'Premium'),
(7, 'Grace', 'Gonzalez', 'grace.gonzalez@email.com', '+81-555-0107', '2023-02-10', 5, 'Standard'),
(8, 'Henry', 'Perez', 'henry.perez@email.com', '+55-555-0108', '2023-02-15', 6, 'Premium'),
(9, 'Iris', 'Turner', 'iris.turner@email.com', '+971-555-0109', '2023-02-20', 7, 'VIP'),
(10, 'Jack', 'Phillips', 'jack.phillips@email.com', '+61-555-0110', '2023-02-25', 8, 'Standard'),
(11, 'Kate', 'Campbell', 'kate.campbell@email.com', '+1-555-0111', '2023-03-01', 1, 'Premium'),
(12, 'Liam', 'Parker', 'liam.parker@email.com', '+1-555-0112', '2023-03-05', 2, 'Standard'),
(13, 'Mia', 'Evans', 'mia.evans@email.com', '+49-555-0113', '2023-03-10', 3, 'VIP'),
(14, 'Noah', 'Edwards', 'noah.edwards@email.com', '+44-555-0114', '2023-03-15', 4, 'Premium'),
(15, 'Olivia', 'Collins', 'olivia.collins@email.com', '+81-555-0115', '2023-03-20', 5, 'Standard');

-- Insert sales data
INSERT INTO sales (sale_id, customer_id, product_id, sale_date, quantity, unit_price, discount_percent, total_amount, sales_rep_id) VALUES
(1, 1, 1, '2023-01-15', 2, 79.99, 10.0, 143.98, 1),
(2, 2, 3, '2023-01-16', 3, 19.99, 0.0, 59.97, 1),
(3, 3, 7, '2023-01-18', 1, 129.99, 5.0, 123.49, 3),
(4, 4, 2, '2023-01-20', 2, 24.99, 0.0, 49.98, 3),
(5, 5, 11, '2023-01-22', 1, 149.99, 15.0, 127.49, 4),
(6, 1, 4, '2023-01-25', 1, 59.99, 10.0, 53.99, 1),
(7, 6, 5, '2023-01-28', 2, 34.99, 0.0, 69.98, 5),
(8, 7, 8, '2023-02-01', 1, 39.99, 0.0, 39.99, 6),
(9, 8, 12, '2023-02-03', 1, 199.99, 20.0, 159.99, 7),
(10, 9, 1, '2023-02-05', 1, 79.99, 25.0, 59.99, 8),
(11, 2, 6, '2023-02-08', 1, 89.99, 0.0, 89.99, 1),
(12, 10, 9, '2023-02-10', 2, 49.99, 0.0, 99.98, 8),
(13, 3, 10, '2023-02-12', 3, 29.99, 5.0, 85.47, 3),
(14, 11, 7, '2023-02-15', 1, 129.99, 0.0, 129.99, 1),
(15, 4, 3, '2023-02-18', 4, 19.99, 0.0, 79.96, 3),
(16, 12, 2, '2023-02-20', 1, 24.99, 0.0, 24.99, 3),
(17, 5, 5, '2023-02-22', 1, 34.99, 15.0, 29.74, 4),
(18, 13, 11, '2023-02-25', 2, 149.99, 10.0, 269.98, 4),
(19, 6, 8, '2023-02-28', 1, 39.99, 0.0, 39.99, 5),
(20, 14, 12, '2023-03-02', 1, 199.99, 15.0, 169.99, 5),
(21, 7, 1, '2023-03-05', 1, 79.99, 0.0, 79.99, 6),
(22, 15, 4, '2023-03-08', 2, 59.99, 5.0, 113.98, 6),
(23, 1, 10, '2023-03-10', 2, 29.99, 10.0, 53.98, 1),
(24, 8, 9, '2023-03-12', 1, 49.99, 0.0, 49.99, 7),
(25, 9, 6, '2023-03-15', 1, 89.99, 25.0, 67.49, 8),
(26, 2, 7, '2023-03-18', 1, 129.99, 0.0, 129.99, 1),
(27, 10, 3, '2023-03-20', 5, 19.99, 0.0, 99.95, 8),
(28, 11, 11, '2023-03-22', 1, 149.99, 5.0, 142.49, 1),
(29, 3, 2, '2023-03-25', 3, 24.99, 0.0, 74.97, 3),
(30, 12, 8, '2023-03-28', 2, 39.99, 0.0, 79.98, 3);

-- Insert marketing campaigns
INSERT INTO marketing_campaigns (campaign_id, campaign_name, start_date, end_date, budget, campaign_type, target_region_id) VALUES
(1, 'Spring Electronics Sale', '2023-03-01', '2023-03-31', 50000.00, 'Seasonal', 1),
(2, 'Back to School Fashion', '2023-02-15', '2023-03-15', 30000.00, 'Seasonal', 2),
(3, 'Home Improvement Drive', '2023-02-01', '2023-04-30', 75000.00, 'Category Focus', 3),
(4, 'Fitness New Year', '2023-01-01', '2023-02-28', 40000.00, 'Seasonal', NULL),
(5, 'Premium Customer VIP', '2023-01-15', '2023-12-31', 25000.00, 'Customer Segment', NULL);

-- Insert campaign performance data
INSERT INTO campaign_performance (performance_id, campaign_id, metric_date, impressions, clicks, conversions, cost) VALUES
(1, 1, '2023-03-01', 15000, 750, 45, 1250.00),
(2, 1, '2023-03-02', 18000, 920, 52, 1450.00),
(3, 2, '2023-02-15', 12000, 600, 38, 980.00),
(4, 2, '2023-02-16', 14500, 725, 41, 1150.00),
(5, 3, '2023-02-01', 20000, 1100, 68, 1800.00),
(6, 3, '2023-02-02', 22000, 1250, 75, 2100.00),
(7, 4, '2023-01-01', 25000, 1500, 95, 2250.00),
(8, 4, '2023-01-02', 28000, 1680, 105, 2520.00),
(9, 5, '2023-01-15', 8000, 480, 35, 720.00),
(10, 5, '2023-01-16', 9500, 570, 42, 855.00);

-- =============================================================================
-- VERIFICATION QUERIES
-- =============================================================================

-- Check table record counts
SELECT 'regions' as table_name, COUNT(*) as record_count FROM regions
UNION ALL
SELECT 'product_categories' as table_name, COUNT(*) as record_count FROM product_categories
UNION ALL
SELECT 'products' as table_name, COUNT(*) as record_count FROM products
UNION ALL
SELECT 'sales_reps' as table_name, COUNT(*) as record_count FROM sales_reps
UNION ALL
SELECT 'customers' as table_name, COUNT(*) as record_count FROM customers
UNION ALL
SELECT 'sales' as table_name, COUNT(*) as record_count FROM sales
UNION ALL
SELECT 'marketing_campaigns' as table_name, COUNT(*) as record_count FROM marketing_campaigns
UNION ALL
SELECT 'campaign_performance' as table_name, COUNT(*) as record_count FROM campaign_performance;

-- Basic data validation
SELECT 
    'Total Sales Revenue' as metric,
    CONCAT('$', FORMAT(SUM(total_amount), 2)) as value
FROM sales
UNION ALL
SELECT 
    'Total Customers' as metric,
    CAST(COUNT(*) as CHAR) as value
FROM customers
UNION ALL
SELECT 
    'Active Products' as metric,
    CAST(COUNT(*) as CHAR) as value
FROM products 
WHERE is_active = TRUE
UNION ALL
SELECT 
    'Marketing Campaigns' as metric,
    CAST(COUNT(*) as CHAR) as value
FROM marketing_campaigns;

-- =============================================================================
-- SETUP COMPLETE
-- =============================================================================

SELECT 'Database setup completed successfully!' as status,
       'You can now run queries from the queries/ folder' as next_steps;
