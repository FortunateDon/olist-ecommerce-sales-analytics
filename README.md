# Olist E-commerce Sales Analytics

An end-to-end e-commerce analytics project exploring sales performance,
customers, products, sellers, and delivery operations using **Microsoft
Excel, MySQL, and Power BI**.

> **Project objective:** Transform raw transactional data into reliable
> business insights and recommendations that can support better
> commercial and operational decisions.

------------------------------------------------------------------------

## Project Overview

This project analyses the Brazilian Olist e-commerce dataset. It follows
a practical analytics workflow: data inspection and preparation,
relational database analysis with SQL, and interactive dashboard
development in Power BI.

The analysis focuses on five business areas:

-   Sales performance and monthly trends
-   Customer activity and purchasing patterns
-   Product and category performance
-   Seller performance
-   Delivery and logistics performance

## Tools and Technologies

  -----------------------------------------------------------------------
  Tool                                Purpose
  ----------------------------------- -----------------------------------
  Microsoft Excel                     Initial data inspection and
                                      preparation

  Power Query                         Data profiling, cleaning, and
                                      transformation

  MySQL / MySQL Workbench             Relational data management,
                                      validation, and SQL analysis

  Power BI                            Data modelling, DAX measures,
                                      visualisation, and dashboards

  GitHub                              Project version control and
                                      documentation
  -----------------------------------------------------------------------

## Dataset

The project uses nine related tables containing approximately **1.29
million records** in total.

  ---------------------------------------------------------------------------
  Table                                         Records Description
  ------------------------ ---------------------------- ---------------------
  `customers`                                    99,441 Customer identifiers
                                                        and location details

  `orders`                                       99,441 Order dates, status,
                                                        and delivery
                                                        information

  `order_items`                                 112,650 Products, sellers,
                                                        prices, and freight
                                                        per order item

  `payments`                                    103,886 Payment types,
                                                        installments, and
                                                        payment values

  `reviews`                                      99,222 Customer review
                                                        scores and comments

  `products`                                     32,951 Product attributes
                                                        and category
                                                        information

  `sellers`                                       3,095 Seller identifiers
                                                        and location details

  `category_translation`                             71 Product category name
                                                        translations

  `geolocation`                                 738,332 Geographic
                                                        coordinates
                                                        associated with
                                                        postal codes
  ---------------------------------------------------------------------------

The tables were related using their relevant identifiers to support
analysis across orders, customers, products, sellers, payments, and
reviews.

## Workflow

### 1. Data Inspection and Preparation

The datasets were inspected before transformation. Data quality checks
covered missing values, unusual values, duplicate records, column types,
and consistency between related tables.

Preparation included: - Reviewing missing values in important fields
rather than deleting incomplete records indiscriminately. -
Investigating duplicate geolocation records and preparing the
geolocation table for analysis. - Reviewing data types and formats for
reliable analysis. - Importing the prepared tables into MySQL. -
Performing relationship checks between key tables.

### 2. SQL Analysis

MySQL was used to explore the data, validate relationships, and answer
business questions. The SQL work included: - Table exploration and
record-count checks - Missing-value and data-quality checks - Joins
across related tables - Aggregations using `GROUP BY` and aggregate
functions - Sorting and filtering results - Date-based analysis - Sales,
customer, product, seller, and delivery analysis

The SQL scripts are available in the [`SQL`](SQL/) folder.

### 3. Power BI Dashboards

Power BI was used to model the prepared data, create analytical
measures, and present findings through three dashboard pages.

#### Executive Sales Overview and Delivery Logistics

Provides a high-level view of sales activity, order trends, and delivery
performance.

#### Product Performance

Explores product and category performance to support comparisons across
the product catalogue.

#### Seller Performance and Customer Insights

Examines seller contributions, shipping-related performance, and
customer patterns.

Dashboard screenshots are available in the [`Images`](Images/) folder.
The Power BI report file is available in [`PowerBI`](PowerBI/).

## Selected Findings

The following findings are based on the SQL results and analysis
completed for this project:

-   **Sales growth:** Comparing January--August 2017 with
    January--August 2018, total order value increased from approximately
    **R\$3.61 million to R\$8.64 million**, a rise of approximately
    **139.4%**.
-   **Order growth:** Order volume increased from **22,693 to 53,774**
    over the same comparable periods, approximately **137.0%** growth.
-   **Peak monthly order value:** November 2017 recorded approximately
    **R\$1.18 million** in total order value across 7,451 orders in the
    monthly analysis.
-   **Customer records:** The analysis identified **96,096 distinct
    customer identifiers** across 99,441 customer records.
-   **Late delivery:** Orders classified as late were delivered an
    average of approximately **8.87 days after their estimated delivery
    dates**.

These results describe the periods and definitions used in the analysis.
They should not be interpreted as forecasts or as proof of the causes
behind observed trends.

## Business Recommendations

The analysis suggests several areas for business attention:

1.  Strengthen customer retention through loyalty initiatives and
    relevant, personalised offers.
2.  Investigate periods of strong sales activity to understand the
    factors contributing to increased demand.
3.  Use product and category performance to inform merchandising and
    inventory decisions.
4.  Monitor seller fulfilment and shipping performance consistently.
5.  Investigate the causes of late deliveries and improve delivery
    communication.
6.  Establish routine data-quality checks and maintain clear
    documentation of data preparation.
7.  Use regularly refreshed dashboards to support operational and
    management reviews.

## Repository Structure

``` text
olist-ecommerce-sales-analytics/
├── Documentation/
│   └── Olist_Ecommerce_Analytics_Report.pdf
├── SQL/
│   ├── 01_Data_Exploration.sql
│   ├── 02_Data_Quality_Checks.sql
│   └── 03_Business_Analysis.sql
├── PowerBI/
│   └── Olist_Ecommerce_Analytics.pbix
├── Images/
│   └── Dashboard screenshots
├── Data/
│   └── Dataset information and source notes
└── README.md
```

## Project Documentation

The full project report is available here:

[View the project
report](Documentation/Olist_Ecommerce_Analytics_Report.pdf)

## How to Explore the Project

1.  Review the dashboard screenshots in [`Images`](Images/).
2.  Read the SQL scripts in [`SQL`](SQL/) to understand the analysis.
3.  Download the `.pbix` file from [`PowerBI`](PowerBI/) and open it
    using Microsoft Power BI Desktop.
4.  Read the full report in [`Documentation`](Documentation/).

**Note:** The Power BI file is stored using Git Large File Storage (Git
LFS). Download the actual file through GitHub's file download interface;
a Git LFS pointer file is not the dashboard itself.

## Limitations

-   The findings depend on the fields and records available in the
    supplied dataset.
-   Missing values and incomplete dates limit some analyses.
-   Observed associations and trends do not establish causation.
-   Product- and seller-level conclusions should be interpreted using
    the detailed dashboard and SQL outputs.

## Author

**Waris Abdulwasiu**\
Data Analytics \| Excel • SQL • Power BI

------------------------------------------------------------------------

*This project was developed as a practical portfolio project to
demonstrate data preparation, SQL analysis, dashboard development, and
business insight communication.*
