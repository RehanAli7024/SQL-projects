-- Marketing Analysis Queries
-- Campaign performance and marketing ROI analysis

-- 1. Campaign Performance Overview
SELECT 
    mc.campaign_id,
    mc.campaign_name,
    mc.campaign_type,
    mc.start_date,
    mc.end_date,
    mc.budget,
    r.region_name as target_region,
    SUM(cp.impressions) as total_impressions,
    SUM(cp.clicks) as total_clicks,
    SUM(cp.conversions) as total_conversions,
    SUM(cp.cost) as total_spent,
    (mc.budget - SUM(cp.cost)) as remaining_budget,
    (SUM(cp.clicks) * 100.0 / NULLIF(SUM(cp.impressions), 0)) as click_through_rate,
    (SUM(cp.conversions) * 100.0 / NULLIF(SUM(cp.clicks), 0)) as conversion_rate,
    (SUM(cp.cost) / NULLIF(SUM(cp.clicks), 0)) as cost_per_click,
    (SUM(cp.cost) / NULLIF(SUM(cp.conversions), 0)) as cost_per_conversion
FROM marketing_campaigns mc
LEFT JOIN regions r ON mc.target_region_id = r.region_id
LEFT JOIN campaign_performance cp ON mc.campaign_id = cp.campaign_id
GROUP BY mc.campaign_id, mc.campaign_name, mc.campaign_type, mc.start_date, mc.end_date, mc.budget, r.region_name
ORDER BY total_conversions DESC;

-- 2. Daily Campaign Performance Tracking
SELECT 
    mc.campaign_name,
    cp.metric_date,
    cp.impressions,
    cp.clicks,
    cp.conversions,
    cp.cost,
    (cp.clicks * 100.0 / NULLIF(cp.impressions, 0)) as daily_ctr,
    (cp.conversions * 100.0 / NULLIF(cp.clicks, 0)) as daily_conversion_rate,
    (cp.cost / NULLIF(cp.clicks, 0)) as daily_cpc,
    (cp.cost / NULLIF(cp.conversions, 0)) as daily_cost_per_conversion
FROM marketing_campaigns mc
JOIN campaign_performance cp ON mc.campaign_id = cp.campaign_id
ORDER BY mc.campaign_name, cp.metric_date;

-- 3. Campaign ROI Analysis (assuming conversion value)
WITH campaign_revenue AS (
    SELECT 
        mc.campaign_id,
        mc.campaign_name,
        SUM(cp.conversions) as total_conversions,
        SUM(cp.cost) as total_cost,
        -- Assuming average conversion value of $75
        SUM(cp.conversions) * 75 as estimated_revenue
    FROM marketing_campaigns mc
    JOIN campaign_performance cp ON mc.campaign_id = cp.campaign_id
    GROUP BY mc.campaign_id, mc.campaign_name
)
SELECT 
    campaign_name,
    total_conversions,
    total_cost,
    estimated_revenue,
    (estimated_revenue - total_cost) as profit,
    ((estimated_revenue - total_cost) / NULLIF(total_cost, 0)) * 100 as roi_percentage,
    (estimated_revenue / NULLIF(total_cost, 0)) as revenue_multiple
FROM campaign_revenue
ORDER BY roi_percentage DESC;

-- 4. Campaign Performance by Type
SELECT 
    campaign_type,
    COUNT(*) as number_of_campaigns,
    AVG(budget) as avg_budget,
    SUM(performance_stats.total_impressions) as total_impressions,
    SUM(performance_stats.total_clicks) as total_clicks,
    SUM(performance_stats.total_conversions) as total_conversions,
    SUM(performance_stats.total_cost) as total_cost,
    AVG(performance_stats.ctr) as avg_click_through_rate,
    AVG(performance_stats.conversion_rate) as avg_conversion_rate,
    AVG(performance_stats.cpc) as avg_cost_per_click
FROM marketing_campaigns mc
JOIN (
    SELECT 
        campaign_id,
        SUM(impressions) as total_impressions,
        SUM(clicks) as total_clicks,
        SUM(conversions) as total_conversions,
        SUM(cost) as total_cost,
        (SUM(clicks) * 100.0 / NULLIF(SUM(impressions), 0)) as ctr,
        (SUM(conversions) * 100.0 / NULLIF(SUM(clicks), 0)) as conversion_rate,
        (SUM(cost) / NULLIF(SUM(clicks), 0)) as cpc
    FROM campaign_performance
    GROUP BY campaign_id
) performance_stats ON mc.campaign_id = performance_stats.campaign_id
GROUP BY campaign_type
ORDER BY avg_conversion_rate DESC;

-- 5. Regional Marketing Performance
SELECT 
    COALESCE(r.region_name, 'All Regions') as target_region,
    r.country,
    COUNT(mc.campaign_id) as campaigns_run,
    SUM(mc.budget) as total_budget_allocated,
    SUM(performance_stats.total_cost) as total_spent,
    SUM(performance_stats.total_conversions) as total_conversions,
    AVG(performance_stats.conversion_rate) as avg_conversion_rate,
    (SUM(performance_stats.total_cost) / NULLIF(SUM(performance_stats.total_conversions), 0)) as cost_per_conversion,
    (SUM(mc.budget) - SUM(performance_stats.total_cost)) as remaining_budget
FROM marketing_campaigns mc
LEFT JOIN regions r ON mc.target_region_id = r.region_id
LEFT JOIN (
    SELECT 
        campaign_id,
        SUM(cost) as total_cost,
        SUM(conversions) as total_conversions,
        (SUM(conversions) * 100.0 / NULLIF(SUM(clicks), 0)) as conversion_rate
    FROM campaign_performance
    GROUP BY campaign_id
) performance_stats ON mc.campaign_id = performance_stats.campaign_id
GROUP BY r.region_name, r.country
ORDER BY total_conversions DESC;

-- 6. Marketing Funnel Analysis
SELECT 
    'Total Impressions' as funnel_stage,
    SUM(impressions) as volume,
    100.0 as percentage,
    0 as drop_off_rate
FROM campaign_performance

UNION ALL

SELECT 
    'Total Clicks' as funnel_stage,
    SUM(clicks) as volume,
    (SUM(clicks) * 100.0 / NULLIF(SUM(impressions), 0)) as percentage,
    (100.0 - (SUM(clicks) * 100.0 / NULLIF(SUM(impressions), 0))) as drop_off_rate
FROM campaign_performance

UNION ALL

SELECT 
    'Total Conversions' as funnel_stage,
    SUM(conversions) as volume,
    (SUM(conversions) * 100.0 / NULLIF(SUM(clicks), 0)) as percentage,
    (100.0 - (SUM(conversions) * 100.0 / NULLIF(SUM(clicks), 0))) as drop_off_rate
FROM campaign_performance;

-- 7. Campaign Budget Utilization
SELECT 
    mc.campaign_name,
    mc.budget,
    COALESCE(SUM(cp.cost), 0) as spent,
    (mc.budget - COALESCE(SUM(cp.cost), 0)) as remaining,
    (COALESCE(SUM(cp.cost), 0) * 100.0 / mc.budget) as budget_utilization_percent,
    CASE 
        WHEN (COALESCE(SUM(cp.cost), 0) * 100.0 / mc.budget) > 90 THEN 'High Utilization'
        WHEN (COALESCE(SUM(cp.cost), 0) * 100.0 / mc.budget) > 70 THEN 'Medium Utilization'
        WHEN (COALESCE(SUM(cp.cost), 0) * 100.0 / mc.budget) > 50 THEN 'Low Utilization'
        ELSE 'Very Low Utilization'
    END as utilization_category,
    DATEDIFF(COALESCE(mc.end_date, CURDATE()), mc.start_date) as campaign_duration_days
FROM marketing_campaigns mc
LEFT JOIN campaign_performance cp ON mc.campaign_id = cp.campaign_id
GROUP BY mc.campaign_id, mc.campaign_name, mc.budget, mc.start_date, mc.end_date
ORDER BY budget_utilization_percent DESC;

-- 8. Time-based Campaign Performance
SELECT 
    DATE_FORMAT(cp.metric_date, '%Y-%m') as month,
    COUNT(DISTINCT mc.campaign_id) as active_campaigns,
    SUM(cp.impressions) as monthly_impressions,
    SUM(cp.clicks) as monthly_clicks,
    SUM(cp.conversions) as monthly_conversions,
    SUM(cp.cost) as monthly_spend,
    (SUM(cp.clicks) * 100.0 / NULLIF(SUM(cp.impressions), 0)) as monthly_ctr,
    (SUM(cp.conversions) * 100.0 / NULLIF(SUM(cp.clicks), 0)) as monthly_conversion_rate
FROM campaign_performance cp
JOIN marketing_campaigns mc ON cp.campaign_id = mc.campaign_id
GROUP BY DATE_FORMAT(cp.metric_date, '%Y-%m')
ORDER BY month;

-- 9. Campaign Effectiveness Score
SELECT 
    mc.campaign_name,
    mc.campaign_type,
    performance_metrics.total_conversions,
    performance_metrics.conversion_rate,
    performance_metrics.cpc,
    performance_metrics.roi_estimate,
    -- Effectiveness score based on multiple factors
    (
        CASE 
            WHEN performance_metrics.conversion_rate >= 5 THEN 30
            WHEN performance_metrics.conversion_rate >= 3 THEN 25
            WHEN performance_metrics.conversion_rate >= 2 THEN 20
            WHEN performance_metrics.conversion_rate >= 1 THEN 15
            ELSE 5
        END +
        CASE 
            WHEN performance_metrics.cpc <= 1 THEN 25
            WHEN performance_metrics.cpc <= 2 THEN 20
            WHEN performance_metrics.cpc <= 3 THEN 15
            WHEN performance_metrics.cpc <= 5 THEN 10
            ELSE 5
        END +
        CASE 
            WHEN performance_metrics.roi_estimate >= 200 THEN 25
            WHEN performance_metrics.roi_estimate >= 150 THEN 20
            WHEN performance_metrics.roi_estimate >= 100 THEN 15
            WHEN performance_metrics.roi_estimate >= 50 THEN 10
            ELSE 5
        END +
        CASE 
            WHEN performance_metrics.total_conversions >= 100 THEN 20
            WHEN performance_metrics.total_conversions >= 50 THEN 15
            WHEN performance_metrics.total_conversions >= 20 THEN 10
            WHEN performance_metrics.total_conversions >= 10 THEN 5
            ELSE 2
        END
    ) as effectiveness_score
FROM marketing_campaigns mc
JOIN (
    SELECT 
        campaign_id,
        SUM(conversions) as total_conversions,
        (SUM(conversions) * 100.0 / NULLIF(SUM(clicks), 0)) as conversion_rate,
        (SUM(cost) / NULLIF(SUM(clicks), 0)) as cpc,
        ((SUM(conversions) * 75 - SUM(cost)) / NULLIF(SUM(cost), 0)) * 100 as roi_estimate
    FROM campaign_performance
    GROUP BY campaign_id
) performance_metrics ON mc.campaign_id = performance_metrics.campaign_id
ORDER BY effectiveness_score DESC;

-- 10. Customer Acquisition Attribution
-- This query estimates which campaigns contributed to customer acquisition
WITH campaign_periods AS (
    SELECT 
        campaign_id,
        campaign_name,
        start_date,
        end_date,
        target_region_id
    FROM marketing_campaigns
),
customer_acquisitions AS (
    SELECT 
        c.customer_id,
        c.registration_date,
        c.region_id,
        c.customer_segment
    FROM customers c
    WHERE c.registration_date >= '2023-01-01'
)
SELECT 
    cp.campaign_name,
    cp.campaign_id,
    r.region_name,
    COUNT(ca.customer_id) as attributed_customers,
    AVG(customer_value.total_spent) as avg_customer_value,
    SUM(customer_value.total_spent) as total_attributed_revenue,
    campaign_cost.total_campaign_cost,
    (SUM(customer_value.total_spent) - campaign_cost.total_campaign_cost) as attributed_profit,
    ((SUM(customer_value.total_spent) - campaign_cost.total_campaign_cost) / NULLIF(campaign_cost.total_campaign_cost, 0)) * 100 as attributed_roi
FROM campaign_periods cp
JOIN regions r ON cp.target_region_id = r.region_id
JOIN customer_acquisitions ca ON ca.region_id = cp.target_region_id 
    AND ca.registration_date BETWEEN cp.start_date AND COALESCE(cp.end_date, CURDATE())
LEFT JOIN (
    SELECT customer_id, SUM(total_amount) as total_spent
    FROM sales
    GROUP BY customer_id
) customer_value ON ca.customer_id = customer_value.customer_id
JOIN (
    SELECT campaign_id, SUM(cost) as total_campaign_cost
    FROM campaign_performance
    GROUP BY campaign_id
) campaign_cost ON cp.campaign_id = campaign_cost.campaign_id
GROUP BY cp.campaign_name, cp.campaign_id, r.region_name, campaign_cost.total_campaign_cost
HAVING attributed_customers > 0
ORDER BY attributed_roi DESC;
