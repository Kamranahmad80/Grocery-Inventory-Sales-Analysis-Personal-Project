# Grocery Inventory & Sales Analysis

## 📌 Project Overview
This project demonstrates an **end‑to‑end data analytics workflow** for a grocery retail dataset, covering **data profiling, cleaning, transformation, business analysis, and visualization**.  
The goal was to create a **clean, analysis‑ready dataset** and deliver actionable insights on inventory health, sales performance, and product expiry management.

---

## 🎯 Objectives
- Identify and resolve **data quality issues** (invalid dates, negative stock, inconsistent formats).
- Standardize and clean raw data for **accurate reporting**.
- Build **reusable SQL views** for operational monitoring (low stock, monthly stock value).
- Generate **business KPIs** for sales, category performance, supplier contribution, and expiry status.
- Prepare the dataset for **Power BI dashboarding** to visualize trends and support decision‑making.

---

## 📂 Dataset
- **Source:** Grocery Inventory and Sales dataset (CSV/Excel)
- **Key Fields:**  
  - Product details (ID, name, category, supplier)
  - Stock levels, reorder thresholds, reorder quantities
  - Unit price, sales volume, inventory turnover
  - Dates received, expiry dates
  - Warehouse location, product status

---

## 🛠️ Tools & Technologies
- **SQL Server** → Data profiling, cleaning, transformation, KPI queries, and view creation
- **Power BI** → Interactive dashboard for KPIs, category trends, low stock alerts, and expiry status
- **Excel** → Initial data inspection and ad‑hoc checks

---

## 🔍 Data Profiling & Quality Checks
Performed in SQL Server:
- Reviewed dataset structure and **date ranges** for `Date_Received` and `Expiration_Date`.
- Counted **unique products, suppliers, and categories**.
- Flagged anomalies:
  - Negative or zero stock/price values
  - Expiry dates earlier than received dates
  - Stock above reorder level but marked as backordered

---

## 🧹 Data Cleaning & Standardization
- Converted inconsistent date formats (MM/DD/YYYY, DD/MM/YYYY) into a unified `DATE` type using `TRY_CONVERT`.
- Removed duplicates and trimmed whitespace from text fields.
- Created a **cleaned table** `GroceryData_Clean` with standardized schema.

---

## 📊 Business Analysis Queries
- **Top 10 Products by Revenue** → `SUM(Sales_Volume * Unit_Price)`
- **Category Performance** → Revenue totals and % share of total sales
- **Supplier Performance** → Revenue contribution and product count
- **Low Stock Alerts** → Products at or below reorder level
- **Expiry Status Classification**:
  - `EXPIRED`: Expiration date before today
  - `EXPIRING_SOON`: ≤ 30 days to expiry
  - `FRESH`: > 30 days to expiry
  - `UNKNOWN`: Missing expiry date

---

## 🗂️ Reusable SQL Views
- **`vw_low_stock`** → Products at or below reorder level
- **`vw_monthly_stock_value`** → Monthly stock value trends for inventory planning

---

## 📈 Key Insights
- Identified **high‑revenue products** and categories driving sales.
- Found **inventory inefficiencies** — products marked as backordered despite sufficient stock.
- Highlighted **expiry risks**, enabling proactive clearance or promotions.
- Revealed **supplier concentration** — a few suppliers accounted for a large share of revenue.

---

## 📊 Power BI Dashboard
The dashboard includes:
- **KPI Cards:** Total Revenue, Low Stock Count, Expired Products
- **Category Revenue Share:** Pie/Donut chart
- **Monthly Stock Value Trend:** Line chart
- **Low Stock Product List:** Table with shortage calculation
- **Expiry Status Distribution:** Bar chart

![Dashboard Screenshot](Capture.PNG "Grocery Inventory Dashboard")
![Dashboard Screenshot](Capture2.PNG "Grocery Inventory Dashboard")



---

## 📦 Deliverables
- **Cleaned dataset:** `GroceryData_Clean`
- **SQL scripts:** Profiling, cleaning, KPI generation
- **Power BI dashboard:** Interactive insights
- **README documentation:** Methodology, queries, and screenshots

---

