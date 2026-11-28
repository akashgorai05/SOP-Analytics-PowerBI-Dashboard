--Executive Financial Summary: 
--Calculate Total Sales, Total Cost, Gross Profit, and Gross Margin Percentage across the entire dataset.

SELECT
	ROUND(SUM(salesamount)::numeric,2)  AS total_sales,
	ROUND(SUM(costamount)::numeric,2) AS total_cost,
	ROUND((SUM(salesamount)-SUM(costamount))::numeric,2) AS gross_profit,
	ROUND(((SUM(salesamount)-SUM(costamount))*100.0/NULLIF(SUM(salesamount),0))::numeric,2) AS gross_margin
FROM fact_sales

--Regional YoY Sales Comparison: 
--Compare Current Year (2026) vs. Last Year (2025) total sales, absolute sales variance, 
--and Year-over-Year (YoY) growth percentage for each region.

WITH cy_sales AS(
	SELECT 
		dc.region,
		EXTRACT(YEAR FROM TO_DATE(fs.datekey::text,'yyyymmdd')) AS year,
		ROUND(SUM(fs.salesamount)::numeric,2) AS CY_sales
	FROM dim_customer AS dc
	JOIN fact_sales AS fs ON dc.customerkey=fs.customerkey
	GROUP BY 1,2
),
py_sales AS(
	SELECT
		year,region,
		CY_sales,
		LAG(CY_sales) OVER (PARTITION BY region ORDER BY year) AS PY_sales
	FROM cy_sales
),
sales_variance AS(
	SELECT
		year,region,
		CY_sales,PY_sales,
		ROUND((CY_sales-PY_sales)::numeric,2) AS sales_variance
	FROM py_sales
)
SELECT
	year,region,CY_sales,PY_sales,sales_variance,
	ROUND((sales_variance*100.0/NULLIF(PY_sales,0))::numeric,2) AS yoy_growth
FROM sales_variance
WHERE year='2026'
ORDER BY 1,2

--Category Revenue & Budget Attainment: 
--Calculate Total Sales, Total Budget, and Budget Achievement Percentage for each product category 
--(Snacks, Beverages, Dairy, Bakery), ordered from highest to lowest sales.

WITH region_sale AS(
	SELECT
		dc.region,
		ROUND(SUM(fc.salesamount)::numeric,2) AS total_sales
	FROM fact_sales AS fc
	JOIN dim_customer AS dc ON fc.customerkey=dc.customerkey
	GROUP BY 1
),
region_budget AS (
	SELECT
		region,
		ROUND(SUM(budgetsales)::numeric,2) AS total_budget
	FROM fact_budget
	GROUP BY 1
)
SELECT
	rs.region,
	rs.total_sales,
	rb.total_budget,
	ROUND((rb.total_budget-rs.total_sales)::numeric,2) AS diff,
	ROUND(((rs.total_sales)*100.0/NULLIF(rb.total_budget,0))::numeric,2) AS budget_achievement
FROM region_budget AS rb
LEFT JOIN region_sale AS rs ON rb.region=rs.region

--Salesperson Performance Ranking: 
--Calculate Total Sales, Gross Profit, and Gross Margin Percentage for each salesperson, 
--and rank them from highest to lowest based on Gross Margin Percentage.

SELECT 
	ds.salespersonname,
	ROUND(SUM(fs.salesamount)::numeric,2) AS total_sales,
	ROUND((SUM(fs.salesamount)-SUM(costamount))::numeric,2) AS gross_profit,
	ROUND(((SUM(fs.salesamount)-SUM(costamount))*100.0/NULLIF(SUM(fs.salesamount),0))::numeric,2) AS gross_margin,
	DENSE_RANK() OVER (ORDER BY ((SUM(fs.salesamount)-SUM(costamount))*100.0/NULLIF(SUM(fs.salesamount),0)) DESC) AS margin_rank
FROM dim_salesperson AS ds
JOIN fact_sales AS fs ON ds.salespersonkey=fs.salespersonkey
GROUP BY 1
ORDER BY 4 DESC
--Product Return Rate & Reason Breakdown: 
--Calculate the overall Return Rate Percentage (Returned Qty / Sold Qty), and 
--separately list total returned units by each return reason (Expired, Damaged, etc.).
WITH total_sold AS(
	SELECT 
		SUM(quantity) AS sold_qty
	FROM fact_sales
),
reason_return AS(
	SELECT
		returnreason,
		SUM(returnqty) AS return_qty
	FROM fact_returns
	GROUP BY 1
)
SELECT
	rr.returnreason,
	rr.return_qty,
	ts.sold_qty,
	ROUND(((rr.return_qty*100.0)/NULLIF(ts.sold_qty,0))::numeric,2) AS return_rate_pct,
	ROUND(((SUM(rr.return_qty) OVER()*100.0)/NULLIF(ts.sold_qty,0))::numeric,2) overall_return_rate
FROM total_sold AS ts
CROSS JOIN reason_return AS rr
ORDER BY 2 DESC

--Plant Production Efficiency & Vendor OTD Summary: 
--Calculate the overall Production Efficiency Percentage (Actual Qty / Planned Qty) across all plants,
--and separately compute total shipments and On-Time Delivery (OTD) Percentage for each transport vendor (DHL, FedEx, BlueDart).

WITH efficiency AS(
	SELECT
		ROUND(SUM(fp.actualqty)::numeric,2) AS actual_qty,
		ROUND(SUM(fp.plannedqty)::numeric,2) AS planned_qty,
		ROUND((SUM(fp.actualqty)*100.0/SUM(fp.plannedqty))::numeric,2) AS production_eff
	FROM fact_production AS fp
),
vendor_otd AS (
	SELECT
		dt.transportvendor,
		COUNT(fs.shipmentid) AS total_shipment,
		COUNT(CASE WHEN ontimeflag='Yes' THEN 1 END) AS otd,
		ROUND((SUM(CASE WHEN ontimeflag='Yes' THEN 1 END)*100.0/NULLIF(COUNT(fs.shipmentid),0))::numeric,2) AS otd_pct
	FROM dim_transport AS dt
	LEFT JOIN fact_shipment AS fs ON dt.transportkey=fs.transportkey
	GROUP BY 1
)
SELECT
	vo.transportvendor,
	vo.total_shipment,
	vo.otd,
	vo.otd_pct,
	e.production_eff
FROM efficiency AS e
CROSS JOIN vendor_otd AS vo

--Net Profit Erosion from Returns: 
--Calculate net profit after deducting the cost/value of returned units for each product category,
--and identify which category suffers the highest profit erosion percentage due to returns.

WITH category_sales AS(
	SELECT
		dp.category,
		ROUND(SUM(fs.salesamount)::numeric,2) AS total_sales,
		ROUND(SUM(fs.costamount)::numeric,2) AS total_cost,
		ROUND((SUM(fs.salesamount)-SUM(fs.costamount))::numeric,2) AS profit,
		ROUND((SUM(fs.costamount)/NULLIF(SUM(fs.quantity),0))::numeric,2) AS avg_unit_cost
	FROM dim_product AS dp
	LEFT JOIN fact_sales fs ON dp.productkey=fs.productkey
	GROUP BY 1
),
category_return AS(
	SELECT 
		dp.category,
		SUM(fr.returnqty) AS total_returned_units
	FROM dim_product AS dp
	LEFT JOIN fact_returns AS fr ON dp.productkey=fr.productkey
	GROUP BY 1
)
SELECT
	cs.category,
	cs.profit,
	cr.total_returned_units,
	ROUND((cr.total_returned_units*cs.avg_unit_cost)::numeric,2) AS return_cost_loss
FROM category_sales AS cs
LEFT JOIN category_return AS cr ON cs.category=cr.category

--Pareto Analysis (80/20 Rule) on Customers: 
--Identify the top customers who collectively contribute to 80% of the company's total gross profit across all regions.

WITH customer_profit AS (
	SELECT
		dc.customername,
		ROUND((SUM(fs.salesamount)-SUM(fs.costamount))::numeric,2) AS profit
	FROM dim_customer AS dc
	LEFT JOIN fact_sales AS fs ON dc.customerkey=fs.customerkey
	GROUP BY 1
),
overall AS(
	SELECT
		customername,
		profit,
		ROUND((SUM(profit) OVER (ORDER BY profit desc)*100.0/SUM(profit) OVER())::numeric,2) AS overall_pct
	FROM customer_profit
)
SELECT *
FROM overall
WHERE overall_pct<=80

--Month-over-Month (MoM) Sales Growth & 3-Month Moving Average: 
--For each product category, compute monthly total sales, Month-over-Month (MoM) percentage growth, 
--and the rolling 3-month average of sales across the timeline.

WITH monthly_sales AS (
	SELECT
		dp.category,
		EXTRACT(year FROM TO_DATE(fs.datekey::text,'yyyymmdd')) AS year,
		EXTRACT(month FROM TO_DATE(fs.datekey::text,'yyyymmdd')) AS month,
		TO_CHAR(TO_DATE(fs.datekey::text,'yyyymmdd'),'Mon-yy') AS month_name,
		ROUND(SUM(salesamount)::numeric,2) AS total_sales
	FROM dim_product AS dp
	JOIN fact_sales AS fs ON dp.productkey=fs.productkey
	GROUP BY 1,2,3,4
),
prev_sales AS(
	SELECT
		year,category,
		month,
		month_name,
		total_sales,
		LAG(total_sales) OVER (PARTITION BY category ORDER BY year,month) AS prev_sales
	FROM monthly_sales
)
SELECT
	category,
	month_name,
	total_sales,
	prev_sales,
	ROUND(((total_sales-prev_sales)*100.0/NULLIF(prev_sales,0))::numeric,2) AS mom_growth_pct,
	ROUND(AVG(total_sales) OVER (PARTITION BY category 
	ORDER BY year,month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)::numeric,2) AS moving_3M_AVG
FROM prev_sales
ORDER BY 1,year,month

--Salesperson Regional Benchmarking: 
--Rank all salespersons within each region by total profit generated, 
--and flag those whose gross margin percentage falls below their respective regional average gross margin.

WITH region_sales AS  (
	SELECT
		ds.region,
		ds.salespersonname,
		ROUND((SUM(salesamount)-SUM(costamount))::numeric,2) AS profit,
		ROUND(((SUM(salesamount)-SUM(costamount))*100.0/NULLIF(SUM(salesamount),0))::numeric,2) AS gross_margin
	FROM dim_salesperson AS ds
	LEFT JOIN fact_sales AS fs ON ds.salespersonkey=fs.salespersonkey
	GROUP BY 1,2
),
region_gross AS(
	SELECT
		region,salespersonname,profit,gross_margin,
		ROUND((AVG(gross_margin) OVER (PARTITION BY region))::numeric,2) AS avg_region_gross,
		DENSE_RANK() OVER (PARTITION BY region ORDER BY profit DESC) AS rank
	FROM region_sales
)
SELECT *,
	CASE
		WHEN gross_margin<avg_region_gross THEN 'Below Avg'
		ELSE 'Above Avg'
	END AS margin_flag
FROM region_gross
ORDER BY region,rank

--Forecast Bias & Demand Planning Accuracy: 
--Calculate Forecast Accuracy (MAPE-based) alongside Net Forecast Bias (Actual Sales Qty - Forecast Qty) by product category 
--and region to identify consistent over-forecasting or under-forecasting.

WITH actual_sales AS (
	SELECT
		dc.region,
		dp.category,
		ROUND(SUM(fs.quantity)::numeric,2) AS actual_qty
	FROM fact_sales fs
	JOIN dim_customer AS dc ON fs.customerkey=dc.customerkey
	JOIN dim_product AS dp ON fs.productkey=dp.productkey
	GROUP BY 1,2
),
forecast_sales AS(
	SELECT
		ff.region,
		dp.category,
		ROUND(SUM(forecastqty)::numeric,2) AS forecast_qty
	FROM dim_product AS dp
	LEFT JOIN fact_forecast AS ff ON dp.productkey=ff.productkey
	GROUP BY 1,2
)
SELECT
	fs.region,
	fs.category,
	acs.actual_qty,
	fs.forecast_qty,
	ROUND((acs.actual_qty-fs.forecast_qty)::numeric,2) AS net_forecast,
	ROUND((100.0-(ABS(acs.actual_qty-fs.forecast_qty)*100.0/NULLIF(acs.actual_qty,0)))::numeric,2) AS forecast_pct,
	CASE
		WHEN (acs.actual_qty-fs.forecast_qty)<0 THEN 'over-forecasting'
		ELSE 'under-forecasting'
	END AS level
FROM actual_sales AS acs
JOIN forecast_sales AS fs ON acs.region=fs.region AND acs.category=fs.category
ORDER BY 1,2

--Worst-Performing Shipping Routes by Vendor: 
--Identify the top 3 worst-performing Warehouse-to-Region shipping routes for each transport vendor (DHL, FedEx, BlueDart)
--based on the lowest On-Time Delivery (OTD) percentage and average delay days.

WITH route_performance AS (
    SELECT 
        dt.transportvendor,
        dc.region AS destination_region,
        COUNT(fs.shipmentid) AS total_shipments,
        ROUND((SUM(CASE WHEN LOWER(fs.ontimeflag) = 'yes' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(fs.shipmentid), 0))::numeric, 2) AS otd_pct,
        ROUND(AVG(TO_DATE(fs.deliverydatekey::text, 'yyyymmdd') - TO_DATE(fs.shipmentdatekey::text, 'yyyymmdd'))::numeric, 2) AS avg_transit_days
    FROM fact_shipment AS fs
    JOIN dim_transport AS dt ON fs.transportkey = dt.transportkey
    JOIN dim_customer AS dc ON fs.customerkey = dc.customerkey
    GROUP BY 1, 2
),
ranked_routes AS (
    SELECT 
        transportvendor,
        destination_region,
        total_shipments,
        otd_pct,
        avg_transit_days,
        DENSE_RANK() OVER (
            PARTITION BY transportvendor 
            ORDER BY otd_pct ASC, avg_transit_days DESC
        ) AS worst_rank
    FROM route_performance
)
SELECT 
    transportvendor,
    destination_region,
    total_shipments,
    otd_pct,
    avg_transit_days,
    worst_rank
FROM ranked_routes
WHERE worst_rank <= 3
ORDER BY transportvendor, worst_rank