# 📊 Sales & Operations Planning (S&OP) Analytics Dashboard

An end-to-end *Power BI Business Intelligence solution* designed to unify commercial, customer, and supply chain performance into a single executive decision-making system.

---

## 🎯 Project Overview

Organizations often struggle with disconnected sales targets, inventory imbalances, and delivery bottlenecks. This end-to-end S&OP analytics project combines a **3-page interactive Power BI dashboard** (custom corporate UI background in *Figma*) and **12 advanced PostgreSQL queries** on top of a **15-table Star Schema** data model to bridge commercial planning with operational execution

## 🛠️ Tools & Tech Stack

* **Power BI Desktop:** Data modeling, DAX measures, Time Intelligence (YTD, YoY, MoM), interactive page navigation, and synced slicers.
* **PostgreSQL (SQL):** Exploratory data analysis, KPI validation, and complex business queries using CTEs, Window Functions (LAG, DENSE_RANK, AVG OVER, Cumulative SUM OVER), and multi-table joins.
* **Figma:** Custom light-theme wireframe backgrounds (Dash 1.png, Dash 2.png, Dash 3.png)
* **Data Source:** Multi-table relational dataset (csv/ folder)

---

## 🗂️ Data Model (Star Schema)
Built a scalable **Star Schema** connecting **8 Dimension Tables** (Date, Product, Customer, Region, Salesperson, Warehouse, Plant, Transport) with **7 Fact Tables** (Sales, Budget, Forecast, Inventory, Production, Shipment, Returns).

![Data Model](Data_Model_Star_Schema.png)

---

## 📈 Dashboard Pages & Key Insights

### 1. Executive Overview
Tracks overall financial health, forecast precision, and regional sales variance.
* **Key Results:** Total Sales **₹35.96M** | Gross Profit **₹16.63M** | Gross Margin **46.24%** | Forecast Accuracy **92.94%** | Budget Achievement **14.8%**
* **Insights:** *North Region* led YoY growth (**+0.8%**), while *East Region* recorded the highest negative variance (**-₹106.28K** / **-4.8%**). **Snacks* generated the top category revenue (**₹12M**).

![Executive Overview](01_Executive_Overview.png)

---

### 2. Sales & Customer Analysis
Evaluates salesperson profitability, product return drivers, and channel/segment performance.
* **Key Results:** Customer Profitability **₹166.30K** | Return Rate **9.94%** | Average Discount **7.50%**
* **Insights:** *Product Expiry (**4.7K** units)* is the primary return driver, followed by *Damaged goods (**4.1K** units)*. Ranked Top 10 high-value customers and top revenue-generating products.

![Sales & Customer Analysis](02_Sales_Customer_Analysis.png)

---

### 3. Operations & Supply Chain
Monitors manufacturing efficiency, warehouse stock movement, and vendor logistics performance.
* **Key Results:** Production Efficiency **96.36%** | Inventory Turnover **1.75** | On-Time Delivery **51.34%**
* **Insights:** Plants maintained strong production efficiency (**96.36%**), whereas vendor logistics (DHL, FedEx, BlueDart) require optimization to improve the **51.34%** on-time delivery rate.

![Operations & Supply Chain](03_Operations_Supply_Chain.png)

---

## 🗄️ SQL Exploratory & S&OP Analysis (PostgreSQL)

To complement the Power BI dashboard and validate business KPIs directly at the database level, **12 analytical SQL queries** (SOP_SQL_Query.sql) were written in PostgreSQL using CTEs, Window Functions (LAG, DENSE_RANK, AVG OVER, Cumulative SUM OVER), and multi-table joins across fact_sales, fact_forecast, fact_shipment, and fact_returns.

### Key Analytical Highlights:
* **Demand & Revenue Trends:** Month-over-Month (MoM) sales growth, 3-month rolling moving averages by category, and YoY performance.
* **Customer & Product Profitability:** Pareto (80/20) profit concentration analysis, net profit erosion from product returns, and salesperson regional benchmarking.
* **Supply Chain & Planning Accuracy:** Forecast accuracy (MAPE) & net forecast bias across regions/categories, On-Time Delivery (OTD %), and worst-performing shipping routes by vendor.

### Sample SQL Queries & Outputs:

#### 1. Month-over-Month (MoM) Sales Growth & 3-Month Moving Average
![MoM Sales Growth Query](mom_sales_growth.png)
Uses LAG() and rolling window frames (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) partitioned by category to track seasonal demand shifts.

#### 2. Pareto Analysis (80/20 Rule) on Customer Profitability
![Pareto Analysis Query](pareto_customers.png)
Identifies that the top **75 customers** collectively generate *80%* of total gross profit, helping prioritize key account retention.

---

## 📁 Repository Structure
* **`S&OP Dashboard.pbix —`** Main interactive Power BI report file.
* **`SOP_Analytics_Presentation.pptx —`** Executive project summary presentation.
* **`csv/ —`** Source dataset files used in the Star Schema model.
* **`01_Executive_Overview.png, 02_Sales_Customer_Analysis.png, 03_Operations_Supply_Chain.png —`** High-resolution dashboard screenshots.
* **`Data_Model_Star_Schema.png —`** Star Schema relationship diagram.
* **`Figma_Backgrounds/ —`** Custom Figma UI layout backgrounds.
* **`SOP_SQL_Query.sql –`** 12 analytical PostgreSQL queries covering demand trends, Pareto profitability, forecast accuracy (MAPE), and vendor OTD performance.
* **`mom_sales_growth.png, pareto_customers.png –`** SQL query and output screenshots.

