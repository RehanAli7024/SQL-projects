# Market Analysis SQL Project

A comprehensive SQL project designed for market analysis and business intelligence, featuring realistic sample data and advanced analytical queries for sales performance, customer segmentation, and marketing campaign analysis.

## 📊 Project Overview

This project provides a complete database schema and analysis framework for market research, including:

- **Sales Analysis**: Track revenue trends, product performance, and seasonal patterns
- **Customer Analytics**: Segment customers, analyze lifetime value, and identify churn risks
- **Marketing Intelligence**: Measure campaign ROI, attribution, and budget utilization
- **Regional Performance**: Compare market performance across different geographical regions

## 🗂️ Project Structure

```
SQL-projects/
├── README.md                    # This file
├── setup.sql                    # Complete database setup script
├── data/
│   ├── schema.sql              # Database schema definitions
│   └── sample_data.sql         # Sample data for testing
└── queries/
    ├── sales_analysis.sql      # Sales performance queries
    ├── customer_analysis.sql   # Customer segmentation & behavior
    └── marketing_analysis.sql  # Marketing campaign analysis
```

## 🚀 Quick Start

### Prerequisites

- MySQL 8.0+ / PostgreSQL 12+ / SQL Server 2019+
- Database management tool (MySQL Workbench, pgAdmin, SSMS, or similar)
- Basic SQL knowledge

### Setup Instructions

1. **Create Database** (optional)
   ```sql
   CREATE DATABASE market_analysis;
   USE market_analysis; -- MySQL
   ```

2. **Run Setup Script**
   ```bash
   # Execute the complete setup script
   mysql -u username -p market_analysis < setup.sql
   ```
   Or run `setup.sql` in your preferred SQL client.

3. **Verify Installation**
   The setup script includes verification queries that will show:
   - Table record counts
   - Basic data validation metrics
   - Confirmation of successful setup

## 📈 Database Schema

### Core Tables

- **`regions`**: Geographic regions and countries
- **`customers`**: Customer information and segmentation
- **`products`**: Product catalog with pricing and categories
- **`sales`**: Transaction records with discounts and amounts
- **`sales_reps`**: Sales representative information
- **`marketing_campaigns`**: Campaign details and budgets
- **`campaign_performance`**: Daily campaign metrics

### Key Relationships

```
regions → customers → sales ← products ← product_categories
regions → sales_reps → sales
regions → marketing_campaigns → campaign_performance
```

## 🔍 Sample Queries

### Sales Analysis Examples

```sql
-- Monthly revenue trends
SELECT 
    DATE_FORMAT(sale_date, '%Y-%m') as month,
    SUM(total_amount) as total_revenue,
    COUNT(*) as total_transactions
FROM sales 
GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
ORDER BY month;

-- Top performing products
SELECT 
    p.product_name,
    SUM(s.total_amount) as total_revenue,
    SUM(s.quantity) as units_sold
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 10;
```

### Customer Segmentation

```sql
-- Customer lifetime value by segment
SELECT 
    customer_segment,
    COUNT(*) as customer_count,
    AVG(total_spent) as avg_lifetime_value
FROM customers c
JOIN (
    SELECT customer_id, SUM(total_amount) as total_spent
    FROM sales GROUP BY customer_id
) s ON c.customer_id = s.customer_id
GROUP BY customer_segment;
```

## 📊 Analysis Categories

### 1. Sales Analysis (`queries/sales_analysis.sql`)
- Monthly sales trends and seasonality
- Product performance rankings
- Regional sales comparison
- Sales representative performance
- Discount impact analysis
- Revenue growth calculations

### 2. Customer Analysis (`queries/customer_analysis.sql`)
- Customer segmentation and behavior
- Lifetime value calculations
- Churn risk identification
- Purchase pattern analysis
- Geographic distribution
- Retention and cohort analysis

### 3. Marketing Analysis (`queries/marketing_analysis.sql`)
- Campaign performance metrics
- ROI and budget utilization
- Marketing funnel analysis
- Customer acquisition attribution
- Regional campaign effectiveness
- Time-based performance trends

## 🎯 Key Metrics & KPIs

### Sales Metrics
- **Revenue Growth Rate**: Month-over-month revenue changes
- **Average Order Value**: Mean transaction amount
- **Product Profitability**: Margin analysis by product/category
- **Sales Velocity**: Units sold over time

### Customer Metrics
- **Customer Lifetime Value (CLV)**: Total expected customer value
- **Customer Acquisition Cost (CAC)**: Cost to acquire new customers
- **Churn Rate**: Percentage of customers at risk
- **Retention Rate**: Customer loyalty measurements

### Marketing Metrics
- **Return on Investment (ROI)**: Campaign profitability
- **Cost Per Acquisition (CPA)**: Marketing efficiency
- **Conversion Rates**: Campaign effectiveness
- **Budget Utilization**: Spending efficiency

## 💡 Use Cases

### Business Intelligence
- Executive dashboards and reporting
- Performance monitoring and alerts
- Trend analysis and forecasting
- Competitive analysis

### Marketing Optimization
- Campaign performance evaluation
- Budget allocation decisions
- Customer targeting strategies
- Channel effectiveness analysis

### Sales Management
- Territory performance comparison
- Sales rep productivity analysis
- Product portfolio optimization
- Pricing strategy evaluation

## 🛠️ Customization

### Adding New Data
```sql
-- Example: Add new product
INSERT INTO products (product_id, product_name, category_id, unit_price, cost_price, launch_date)
VALUES (13, 'New Product Name', 1, 99.99, 45.00, CURDATE());

-- Example: Add new sale
INSERT INTO sales (sale_id, customer_id, product_id, sale_date, quantity, unit_price, total_amount, sales_rep_id)
VALUES (31, 1, 13, CURDATE(), 1, 99.99, 99.99, 1);
```

### Modifying Queries
All queries are modular and can be customized:
- Adjust date ranges for different time periods
- Modify customer segments or product categories
- Add new calculated fields and metrics
- Change aggregation levels (daily, weekly, quarterly)

## 📝 Sample Data Details

The project includes realistic sample data:
- **8 regions** across 4 continents
- **15 customers** with different segments (Standard, Premium, VIP)
- **12 products** across 6 categories
- **30 sales transactions** spanning Q1 2023
- **8 sales representatives** with varying commission rates
- **5 marketing campaigns** with performance data

## 🔧 Database Compatibility

### MySQL
- Fully compatible with MySQL 8.0+
- Uses MySQL-specific date functions (`DATE_FORMAT`, `CURDATE()`)

### PostgreSQL
- Minor adjustments needed for date functions
- Replace `DATE_FORMAT` with `TO_CHAR`
- Replace `CURDATE()` with `CURRENT_DATE`

### SQL Server
- Compatible with SQL Server 2019+
- May need syntax adjustments for date functions
- Replace `LIMIT` with `TOP`

## 🤝 Contributing

Feel free to contribute by:
- Adding new analytical queries
- Expanding the sample dataset
- Creating visualization templates
- Improving documentation
- Adding support for other databases

## 📄 License

This project is open source and available under the MIT License.

## 🆘 Support

For questions or issues:
1. Check the verification queries in `setup.sql`
2. Ensure your database version is compatible
3. Review the sample queries for syntax examples
4. Verify foreign key relationships are properly established

---

**Happy Analyzing!** 🎉

This project provides a solid foundation for market analysis and can be extended to meet specific business requirements. The modular structure makes it easy to adapt for different industries and use cases.
