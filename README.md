# Superstore_Sales_Project
Store Sales Data Analysis & Forecasting

# Project Overview

This repository contains a comprehensive SQL-based analysis of store sales data. The analysis covers data preparation, cleaning, validation, feature engineering, exploratory data analysis (EDA), customer segmentation, product insights, and forecasting strategies.

The goal is to provide actionable insights for sales performance, customer behavior, product profitability, and business growth opportunities.

🗂 Data Preparation & Cleaning

Before analysis, the following steps were performed to ensure high-quality data:

Remove duplicate rows
Ensured uniqueness based on Row_ID.

Handle missing values

Rows with critical missing values (Order_Date, Ship_Date, Customer_ID, Sales, Profit) were removed.

Missing text fields (Segment, Region, Category) were replaced with 'Unknown'.

Convert data types

Date fields: Order_Date, Ship_Date → DATE

Numeric fields: Sales, Profit, Discount → DECIMAL, Quantity → INT

Postal code maintained as NVARCHAR(20)

Consistency & logic checks

Trimmed spaces and standardized text.

Validated Ship_Date >= Order_Date.

Feature Engineering
Added derived fields:

Order_Year, Order_Month

Shipping_Days (difference between order and ship date)

Profit_Margin (Profit / Sales)

Outlier detection
Identified unusual discounts (>80%), negative profits, and extremely high quantities (>100).

Validation checks

Verified unique customer mapping and region-state consistency.

🔍 Data Analysis & Insights
1. Sales & Revenue Performance

Total revenue and profit over selected period

Month-over-month and year-over-year trends

Peak sales periods

Average order value (AOV)

High-value orders (> $500) contribution

Top revenue and profit-generating customers

Regional revenue contributions and underperforming states/cities

Discount impact on profit

2. Orders & Shipping

Total orders per month

Average order size (items per order)

Average delivery time

Most popular and profitable shipping modes

Late delivery patterns (>5 days)

Average discount per order

Discount effectiveness analysis

Customers who frequently purchase during discounts

3. Customer Segment Analysis

Most profitable customer segments

Customer Lifetime Value (LTV) by segment

Fastest-growing segments (YoY)

Most frequent buyers

New vs. repeat customers

Loyalty analysis by region

Top customers by discount usage

Segment price sensitivity

Shipping mode preferences by segment

4. Product & Category Insights

Highest revenue-generating categories and sub-categories

Products with highest profit margins

Top-selling products by quantity

Profitable low-sales products

Negative profit-margin products

Frequently bundled products (cross-sell opportunities)

Average discount per category

Clearance sale opportunities (low sales, low profit)

Best-selling product per region

Dependence on top-selling products

5. Growth, Forecasting & Strategy

Year-over-year revenue growth

Compound monthly growth rate (CMGR)

Profit margin trends

Fastest-growing categories

Regions declining in sales

Forecasted sales and profit for next quarter/year

Profit improvement scenarios by reducing discounts

Opportunities to expand into underserved regions

Target segments/regions for marketing campaigns

Bottom 10% unprofitable product impact on overall profit

🛠 Technologies Used

SQL Server / T-SQL: For data preparation, cleaning, and analysis

Data Transformation & Feature Engineering: Handling dates, numeric calculations, derived metrics

Analytical Functions: Window functions (ROW_NUMBER, RANK, LAG), CTEs, aggregations

Business Intelligence: Insights on sales, customers, products, and regions

📈 Outcome & Business Value

Cleaned and enriched dataset ready for detailed analytics

Identification of key revenue drivers and profit levers

Insights into customer behavior, segment preferences, and loyalty

Forecasted sales and profit for strategic planning

Recommendations for discount strategy and product portfolio optimization

Identification of potential growth areas in underserved regions

⚡ How to Use This Repository

Clone the repository:

git clone https://github.com/<your_username>/store-sales-analysis.git


Connect to your SQL Server database.

Execute the scripts step by step for:

Data cleaning & preparation

Exploratory analysis

Customer and product insights

Forecasting and strategy simulations

📄 Author

Julkar Naien Rakib – Business Analyst & Data Enthusiast

LinkedIn
