# FreshMart Customer Basket Analysis

## 1. Project Overview
This project investigates why FreshMart's average customer basket is getting smaller. The analysis uses transaction, store and stockout data from 2025 to identify patterns in customer purchasing behaviour and factors associated with the decline in basket value.

The project follows the data analytics process, from data cleaning and SQL analysis to dashboard development and business recommendations.

## 2. Business Question
**Why is FreshMart's average customer basket getting smaller?**

The project aims to understand:
- How average basket value changed throughout 2025.
- How the number of items per basket changed.
- Whether loyalty membership is associated with higher spending.
- How basket performance differs across stores and provinces.
- Whether competitor presence and stockout days are associated with smaller baskets.

## 3. Tools and Technologies
- **Databricks:** SQL queries, data cleaning, data transformation and analysis.
- **Excel:** Data analysis, charts and dashboard development.
- **Power BI:** Interactive dashboard development and visualisation.
- **Looker Studio:** Interactive dashboards and business reporting.
- **Base44:** Dashboard development and data visualisation.

## 4. Project Process

### Data Understanding and Preparation
- Examined the transactions, stores and stockouts datasets.
- Reviewed data types, missing values and data quality.
- Identified records requiring attention.
- Prepared cleaned datasets while retaining flagged records for analysis.

### SQL Analysis
- Used SQL in Databricks to clean and analyse the datasets.
- Joined transaction, store and stockout information.
- Created a final analysis table.
- Investigated basket value, basket size, loyalty membership, competitor presence and stockouts.

### Data Visualisation
- Developed charts and dashboards in Excel.
- Created interactive dashboards in Power BI.
- Built a reporting dashboard in Looker Studio.
- Developed a dashboard using Base44.

## 5. Key Findings

- FreshMart recorded **64,330 transactions** during 2025.
- The average basket value was **R275.08**.
- Customers purchased an average of **13.45 items per basket**.
- Average basket value declined from **R290.01** in the first half of the year to **R261.10** in the second half.
- Average items per basket declined from **14.22 to 12.72**.
- **41 out of 42 stores** experienced a decline in average basket value.
- Loyalty members spent approximately **R34.33 more per transaction** than non-members.
- Transactions on stockout days had a lower average basket value than transactions on non-stockout days.

## 6. Business Insights and Recommendations

Based on the findings, FreshMart should consider:

- Strengthening customer loyalty programmes to encourage repeat purchases.
- Investigating why customers are purchasing fewer items per transaction.
- Reviewing product availability and stock management.
- Monitoring stores experiencing the largest declines.
- Reviewing competitor activity and its relationship with customer spending.
- Tracking average basket value and items per basket regularly.

*The observed relationships with competitor presence and stockouts should not be interpreted as proof of causation.*

## 7. Project Deliverables

The project includes:
- Original dataset.
- SQL analysis and queries.
- Excel dashboard.
- Power BI dashboard.
- Looker Studio dashboard.
- Base44 dashboard.
- Business analysis presentation.
- Project planning mind map and Gantt chart.

## 8. Project Structure

```text
FreshMart-Customer-Basket-Analysis/
│
├── README.md
├── Dataset/
│   └── FreshMart_Dataset.csv
│
├── Databricks_SQL/
│   └── SQL_Analysis.sql
│
├── Excel/
│   └── Excel_Dashboard.xlsx
│
├── PowerBI/
│   └── PowerBI_Dashboard
│
├── Looker_Studio/
│   └── Dashboard_Screenshots
│
├── Base44/
│   └── Dashboard_Screenshots
│
├── Presentation/
│   └── FreshMart_Business_Analysis.pptx
│
└── Project_Planning/
    ├── Gantt_Chart.xlsx
    └── Mind_Map.pdf
```

## 9. Conclusion

The analysis shows that FreshMart experienced a decline in average basket value and the number of items purchased per transaction during 2025. The findings highlight opportunities to improve customer loyalty, product availability and store-level performance.

This project demonstrates the use of SQL, Excel and business intelligence tools to transform raw data into meaningful insights that can support business decision-making.

## 10. Author
**Prepared by:** Khumbulo

**Role:** Data Analyst
