# DataCo Supply Chain — Azure Data Engineering Project

An end-to-end data engineering pipeline built on Microsoft Azure, using a low/no-cost lab setup. The project ingests a 180K+ row supply chain dataset, transforms it through a serverless pipeline, and visualizes business insights in an interactive Power BI dashboard.

## Project Overview

This project demonstrates a complete data engineering workflow:
- Raw data ingestion into a data lake
- Pipeline orchestration with Azure Data Factory
- Serverless SQL-based transformation with Azure Synapse Analytics
- Business intelligence dashboard in Power BI

**Dataset:** [DataCo Smart Supply Chain Dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) — ~180,519 rows, 53 columns covering orders, shipping, customers, products, and sales.

## Architecture

```
Raw CSV (local)
      |
      v
Azure Data Lake Storage Gen2 (ADLS Gen2)
  └── sales-data/Raw/  (raw ingestion)
      |
      v
Azure Data Factory (Copy Activity Pipeline)
      |
      v
ADLS Gen2 — sales-data/Processed/  (copied data)
      |
      v
Azure Synapse Analytics (Serverless SQL Pool)
  - OPENROWSET queries directly on data lake files
  - CETAS (CREATE EXTERNAL TABLE AS SELECT) for transformation
  - Output: cleaned Parquet table with 45 curated columns
      |
      v
Power BI Desktop
  - Connected via Synapse Serverless SQL endpoint
  - Data cleaning in Power Query (data types, duplicates, blanks, filters)
  - Multi-page interactive dashboard with synced slicers
```

## Tools & Services Used

| Tool/Service | Purpose |
|---|---|
| Azure Data Lake Storage Gen2 | Raw and processed data storage |
| Azure Data Factory | Pipeline orchestration (Copy Activity) |
| Azure Synapse Analytics (Serverless SQL) | On-demand querying and transformation directly on data lake files |
| Power BI Desktop | Data modeling, cleaning, and dashboard visualization |

## Data Transformation Steps

1. **Ingestion:** Raw 92MB CSV uploaded to `Raw` container in ADLS Gen2.
2. **Pipeline:** ADF Copy Activity moves data from `Raw` to `Processed` container.
3. **Querying:** Synapse Serverless SQL queries the CSV directly using `OPENROWSET`, no data duplication needed.
4. **Column curation:** Reduced from 53 raw columns to 45 relevant columns; dropped PII fields (customer email, name, password, street address) and unused fields (product description, product image).
5. **CETAS transformation:** Created an external table (`CleanedSupplyChainData_Final`) stored as Parquet for efficient querying.
6. **Power Query cleaning:** Removed duplicate rows, removed blank rows in key fields, fixed date/time data types, filtered invalid (negative/zero) sales values.

## Dashboard Highlights

**Page 1 — Sales Overview**
- KPI cards: Total Sales, Total Orders, Total Profit, Avg Delivery Delay, Late Delivery %
- Sales by Order Region (bar chart)
- Sales trend by Month (line chart)
- Delivery delay by Shipping Mode (clustered column chart)
- Sales by Customer Segment and Order Region
- Geographic sales distribution (map)
- Synced slicers: Order Region, Order Date, Shipping Mode, Customer Segment

**Page 2 — Detailed Insights**
- Top Products by Sales
- Category Name by Sales
- Profit by Category
- Top Orders by State

## Key Insights

- Western Europe and Central America are the top-performing regions by total sales, with Western Europe showing higher average order value.
- Same Day shipping shows the lowest scheduled-vs-actual delivery delay among shipping modes.
- Roughly half of all orders fall into the "late delivery risk" category, indicating an opportunity to improve logistics planning.
- Fishing and Camping & Hiking are the top-selling product categories.

## Cost Management

This project was built entirely within Azure's low/no-cost lab practices:
- Serverless/consumption-based services only (no always-on compute)
- LRS redundancy, Hot access tier, Central India region (lowest-cost Azure region)
- Synapse Serverless SQL (pay-per-query, ~$5/TB scanned) instead of Dedicated SQL Pools
- **Total project cost: under ₹5 (~$0.06 USD)**

## Project Structure

```
├── README.md
├── sql/
│   └── cetas_transformation.sql      # Synapse transformation scripts
├── dashboard/
│   └── SupplyChain_Sales_Dashboard.pbix
└── screenshots/
    └── dashboard_page1.png
    └── dashboard_page2.png
```

## Future Improvements

- Automate pipeline with scheduled triggers
- Add data quality validation step (schema checks, anomaly detection)
- Migrate exploratory transformation logic to a Databricks/PySpark notebook for comparison
- Add row-level security in Power BI for region-based access control
