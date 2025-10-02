🏬 Store Sales Analysis & Forecasting

🔹 Project Overview

This project provides a comprehensive analysis of store sales data to uncover insights on revenue, profit, customer behavior, product performance, and business growth opportunities.

Key goals:

Clean & validate raw sales data

Identify trends and outliers

Understand customer segments & loyalty

Optimize discount strategy & product portfolio

Forecast future sales and profits

🧹 Data Preparation & Cleaning

✅ Removed duplicates based on Row_ID

✅ Handled missing values: removed critical missing rows, replaced text fields with 'Unknown'

✅ Converted dates, numeric fields, and maintained postal codes as text

✅ Standardized text, trimmed spaces, checked date logic (Ship_Date >= Order_Date)

✅ Created derived metrics:

Order_Year, Order_Month

Shipping_Days

Profit_Margin

✅ Detected outliers: extreme discounts (>80%), negative profits, high quantities (>100)

📊 Key Analysis & Insights
1️⃣ Sales & Revenue

Total revenue & profit over time

Peak sales months/quarters

Average order value (AOV)

Contribution from high-value orders (>$500)

Top revenue/profit-generating customers

Regional revenue contributions & underperforming states

2️⃣ Orders & Shipping

Monthly order volume

Average items per order

Average shipping days & late deliveries (>5 days)

Shipping mode popularity & profitability

Discount impact on sales & profit

3️⃣ Customer Segments

Most profitable segments (Consumer, Corporate, Home Office)

Lifetime Value (LTV) of segments

Frequent buyers & loyal customers

New vs repeat customer ratio

Price sensitivity analysis

4️⃣ Product & Category Insights

Top categories & sub-categories by sales & profit

High-margin & profitable low-sales products

Negative-profit products & clearance candidates

Cross-sell opportunities (products bought together)

Best-selling products by region

Top 10% products driving overall revenue

5️⃣ Growth, Forecasting & Strategy

YoY revenue growth & CMGR

Profit margin trends over time

Fastest-growing categories & declining regions

Forecasted sales & profit for next quarter/year

Impact of discount reduction on profit

Opportunities for expansion in underserved regions

Marketing segment/region targeting recommendations

🛠 Tools & Technologies

SQL Server / T-SQL – data prep, cleaning, feature engineering

Window functions & CTEs – trend & segmentation analysis

Business insights – sales, customers, products, and forecasting metrics

📈 Visual Highlights
Insight	Description
📅 Sales Trend	Month-over-month revenue & profit trend
🏆 Top Customers	Top 10 customers by sales & profit
🛒 Product Insights	High-margin products & cross-sell opportunities
🌍 Regional Performance	Underperforming regions & loyal customer mapping
📊 Forecasting	Forecasted sales & profit for next quarter/year

Screenshots & dashboards can be added here for a stronger portfolio presentation.

🚀 Getting Started

Clone the repository:

git clone https://github.com/<JulkarNaien>/store-sales-analysis.git


Connect to your SQL Server database.

Run scripts sequentially:

Data Cleaning & Preparation

Feature Engineering

Exploratory Analysis

Customer & Product Insights

Forecasting & Strategy

💡 Author

Julkar Naien Rakib – Business Analyst & Data Enthusiast
LinkedIn
