# Global Superstore — End-to-End Data Engineering Project

## 1. Project Overview

This project demonstrates an end-to-end retail data engineering solution using Databricks and Medallion Architecture. Raw sales, returns and regional manager data are ingested, transformed, validated and aggregated into business-ready datasets for analytical reporting.

## 2. Business Objectives

- Analyse global sales and profitability.
- Evaluate regional and product category performance.
- Identify monthly revenue trends and seasonality.
- Monitor order return rates and shipping performance.
- Automate data processing and analytical reporting.

## 3. Data Pipeline Implementation

### Bronze Layer

- Ingested three CSV datasets using Auto Loader.
- Created three Delta streaming tables.
- Standardised column names and added ingestion metadata.
- Supported incremental data ingestion.

### Silver Layer

- Converted data into appropriate data types.
- Standardised text values and handled empty strings.
- Implemented data quality expectations.
- Combined Orders, Returns and People using SQL joins.
- Created four materialized views.

### Gold Layer

Developed seven business-ready materialized views:

- Overall sales summary
- Regional performance
- Category and subcategory performance
- Monthly sales trends and revenue growth
- Returns analysis
- Shipping performance


## 4 Data Architecture

```mermaid
flowchart TD
    A[Global Superstore CSV Files] --> B[Unity Catalog Volumes]
    B --> C[Bronze - Auto Loader]
    C --> D[Silver - Cleaning and Validation]
    D --> E[Gold - Business Aggregations]
    E --> F[Databricks AI/BI Dashboard]

    G[Lakeflow Jobs] -.-> C
    G -.-> D
    G -.-> E

    style C fill:#CD7F32,color:#fff
    style D fill:#C0C0C0,color:#222
    style E fill:#FFD700,color:#222
    style F fill:#2563EB,color:#fff
    style G fill:#7C3AED,color:#fff
```
