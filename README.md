# 🏢 AdventureWorks - Advanced SQL Business Analysis
SQL Server | Advanced SQL | Business Intelligence

---

## 📌 Overview
Business-driven SQL analysis of the **AdventureWorks** database,
a fictional multinational bicycle manufacturer.

15 queries across 5 business themes answering real commercial
questions on sales performance, customer value, product
profitability and supply chain quality.

---

## 🗂️ Database
**Source:** [AdventureWorks2019 - Microsoft](https://github.com/Microsoft/sql-server-samples/releases/tag/adventureworks)

- Multi-schema : Sales, Production, Purchasing, HR, Person
- Tool : **Microsoft SQL Server**

---

## 🛠️ SQL Skills
| Skill | Detail |
|---|---|
| **Joins** | INNER JOIN, LEFT JOIN across 2 to 4 tables |
| **Aggregations** | SUM, COUNT, AVG, ROUND |
| **Conditional Logic** | CASE WHEN, NULLIF, COALESCE |
| **Date Functions** | DATEADD, MONTH, YEAR |
| **Subqueries** | Nested SELECT for dynamic filtering |
| **Type Conversion** | CAST, FLOAT for decimal precision |
| **Financial Calculations** | Revenue, Cost, Gross Profit, Margin % |

---

## 🔍 Key Business Findings

### 💰 Revenue and Profitability
- Bikes drive **82% of total revenue** ($94.6M), representing a critical category concentration risk
- Mountain-200 dominates the Top 10 with 6 variants, indicating strong single product line dependency
- **10 products with negative margins** identified, led by Long-Sleeve Logo Jersey (-27.46%) and Road-650 Red (-$153K absolute loss), representing an immediate repricing opportunity

### 👥 Customer Value
- **Pareto effect confirmed** : 509 VIP customers (2.6% of base) generate **73% of revenue** ($90.7M)
- Store customers (1,336) outperform Online (18,484) with average orders of $67,946 vs $1,755, making the store channel **39x more valuable**
- Top customer Roger Harui : 13 orders, $989K revenue

### 🌍 Regional Performance
- Southwest US leads at $4.4M, followed by Northwest US ($3.4M) and Australia ($3.1M)
- North America represents 3 of the Top 5 territories

### 🔧 Supply Chain Quality
- Flat Washer 1 and 6 show the highest rejection rate at **8.47%**, flagging a quality control priority
- Metal Tread Plate recorded 550 rejected units, the largest absolute quality recovery opportunity

---

## 💡 SQL Highlights

```sql
-- Dynamic date filtering with subquery
WHERE OrderDate >= (
    SELECT DATEADD(MONTH, -12, MAX(OrderDate))
    FROM Sales.SalesOrderHeader
)

-- Margin calculation with CAST and NULLIF
ROUND(
    CAST((Total_Revenue - Total_Cost) AS FLOAT)
    / NULLIF(Total_Revenue, 0) * 100
, 2) AS Margin_Rate_Pct

-- Customer segmentation
CASE 
    WHEN SUM(TotalDue) < 1000  THEN 'Low'
    WHEN SUM(TotalDue) <= 5000 THEN 'Medium'
    WHEN SUM(TotalDue) <= 10000 THEN 'High'
    ELSE 'VIP'
END AS Segment
```

---

## 📁 Files

```
AdventureWorks-SQL-Analysis/
├── README.md
└── queries/
    └── adventureworks_analysis.sql
```

---

## 🔗 Related Projects

- [Chinook Music Store - SQL Analysis](https://github.com/diahandahame/Chinook-SQL-Analysis)
- [Superstore - Power BI Dashboard](https://github.com/diahandahame/Superstore-PowerBI-Dashboard)
- [Superstore - Excel Dashboard](https://github.com/diahandahame/Sales-Analysis-Excel-Dashboard)

---

## 👤 Author

**Handahamé DIA** - Quantitative Economist | Sales and Data Analyst

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Handahamé_DIA-blue?logo=linkedin)](https://www.linkedin.com/in/handahame-dia/)
[![GitHub](https://img.shields.io/badge/GitHub-diahandahame-black?logo=github)](https://github.com/diahandahame)
