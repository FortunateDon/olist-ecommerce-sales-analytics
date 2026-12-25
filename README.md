<div align="center">

# Olist E-commerce Sales Analytics

**An end-to-end Brazilian e-commerce analytics project using Excel, MySQL and Power BI**

[![Excel](https://img.shields.io/badge/Excel-Data_Preparation-217346?logo=microsoftexcel&logoColor=white)](#tools-and-technologies)
[![MySQL](https://img.shields.io/badge/MySQL-SQL_Analysis-4479A1?logo=mysql&logoColor=white)](#tools-and-technologies)
[![Power BI](https://img.shields.io/badge/Power_BI-Dashboards-F2C811?logo=powerbi&logoColor=black)](#power-bi-dashboards)

</div>

## Project overview

This project explores the Brazilian Olist e-commerce dataset to understand sales performance, customer activity, product and seller performance, and delivery operations.

The work follows an end-to-end analytics workflow: data inspection and preparation, relational database analysis with SQL, and dashboard development in Power BI. The objective is to turn raw transactional records into useful business findings and practical recommendations.

## Business questions

The analysis was structured around questions such as:

- How did order volume and total order value change over time?
- Which products and product categories contribute most to sales?
- How does seller performance vary across the marketplace?
- What patterns can be observed in customer purchasing activity?
- How well are orders delivered against their estimated delivery dates?
- What data-quality issues need to be considered when interpreting the results?

## Tools and technologies

| Tool | How it was used |
|---|---|
| Microsoft Excel | Initial data inspection and preparation |
| Power Query | Data profiling, cleaning and transformation |
| MySQL / MySQL Workbench | Relational data management, validation and SQL analysis |
| Power BI | Data modelling, DAX measures and interactive dashboards |
| GitHub | Project documentation and version control |

## Dataset

The project uses nine related tables containing **1,288,788 records in total**.

| Table | Records | Description |
|---|---:|---|
| `customers` | 99,441 | Customer identifiers and location details |
| `orders` | 99,441 | Order status, purchase dates and delivery information |
| `order_items` | 112,650 | Products, sellers, prices and freight per order item |
| `payments` | 103,886 | Payment types, installments and payment values |
| `reviews` | 99,222 | Customer review scores and comments |
| `products` | 32,951 | Product attributes and category information |
| `sellers` | 3,095 | Seller identifiers and location details |
| `category_translation` | 71 | Product category translations |
| `geolocation` | 738,332 | Geographic coordinates associated with postal codes |

The tables were connected through their relevant identifiers to support analysis across orders, customers, products, sellers, payments and reviews.

## Project workflow

### 1. Data inspection and preparation

The datasets were examined before analysis. Data-quality checks covered missing values, unusual values, duplicate geolocation records, column data types and consistency between related tables.

Preparation included:
- Investigating missing values rather than deleting incomplete records indiscriminately.
- Reviewing and preparing geolocation records for analysis.
- Checking column formats and data types.
- Importing the prepared tables into MySQL.
- Validating key relationships between tables.

### 2. SQL analysis

MySQL was used to explore the database, validate records and answer business questions. The SQL work included:

- Table exploration and record-count checks.
- Missing-value and data-quality checks.
- Joins across related tables.
- Aggregations using `GROUP BY` and aggregate functions.
- Filtering, sorting and date-based analysis.
- Sales, customer, product, seller and delivery analysis.

The scripts are in the [`SQL`](SQL/) folder.

### 3. Power BI dashboards

Power BI was used to model the prepared data, create analytical measures and communicate the results through five dashboard pages.

## Power BI dashboards

### Executive Sales Overview and Delivery Logistics

High-level view of sales activity, order trends and delivery performance.

![Executive Sales Overview](Images/executive-sales-overview.png)
![Delivery Logistics](Images/delivery-logistics.png)

### Product Performance

Explores product and category performance to support comparisons across the product catalogue.

![Product Performance](Images/product-performance.png)

### Seller Performance and Customer Insights

Examines seller contributions, shipping-related performance and customer patterns.

![Customer Insights](Images/customer-insights.png)
![Seller Performance](Images/seller-performance.png)


## Selected findings

The following findings are based on the SQL results and analysis completed for this project:

- **Sales growth:** Comparing January–August 2017 with January–August 2018, total order value increased from approximately **R$3.61 million to R$8.64 million**, an increase of approximately **139.4%**.
- **Order growth:** Order volume increased from **22,693 to 53,774** over the same comparable periods, approximately **137.0%** growth.
- **Highest monthly order value:** November 2017 recorded approximately **R$1.18 million** in total order value across 7,451 orders in the monthly analysis.
- **Customer identifiers:** The analysis identified **96,096 distinct customer identifiers** across 99,441 customer records.
- **Late delivery:** Orders classified as late were delivered an average of approximately **10.62 days after their estimated delivery dates**.

These findings describe the periods and definitions used in this analysis. They should not be interpreted as forecasts or proof of the causes behind the observed trends.

## Business recommendations

Based on the analysis, the project recommends that the marketplace:

1. Strengthen customer retention through loyalty initiatives and relevant, personalised offers.
2. Investigate periods of strong sales activity to understand the factors contributing to increased demand.
3. Use product and category performance to inform merchandising and inventory decisions.
4. Monitor seller fulfilment and shipping performance consistently.
5. Investigate the causes of late deliveries and improve delivery communication.
6. Establish routine data-quality checks and document data-preparation procedures.
7. Use regularly refreshed dashboards to support operational and management reviews.

## Repository structure

```text
olist-ecommerce-sales-analytics/
├── Documentation/
│   └── Olist_Ecommerce_Analytics_Report.pdf
├── SQL/
│   ├── 01_Data_Exploration.sql
│   ├── 02_Data_Quality_Checks.sql
│   └── 03_Business_Analysis.sql
├── PowerBI/
│   └── Olist_Ecommerce_Sales_Analytics.pbix
├── Images/
│   ├── executive-sales-overview.png
│   ├── product-performance.png
│   ├──customer-insights.png 
│   ├──delivery-logistics.png
│   └──seller-performance.png
├── Data/
│   └── Dataset information and source notes
└── README.md
```

## Explore the project

- **[Read the full project report](Documentation/Olist_Ecommerce_Analytics_Report.pdf)**
- **[View the SQL scripts](SQL/)**
- **[View the Power BI dashboard file](PowerBI/Olist_Ecommerce_Sales_Analytics.pbix)**
- **[Browse dashboard screenshots](Images/)**

The Power BI report is stored using Git Large File Storage (Git LFS). Download the actual `.pbix` file through GitHub's file page and open it with Power BI Desktop. A Git LFS pointer file is not the dashboard itself.

## Limitations

- Findings are limited to the fields and records available in the supplied dataset.
- Missing values and incomplete dates restrict some analyses.
- Observed trends do not establish causation.
- Product- and seller-level conclusions should be interpreted alongside the detailed dashboard and SQL outputs.

## Author

**Waris Abdulwasiu**  
Data Analytics | Excel · SQL · Power BI

---

*Developed as a practical portfolio project demonstrating data preparation, relational database analysis, dashboard development and business insight communication.*
