# Assignment 07: Data Warehouse for X-Mart

## Problem Statement
X-Mart has different malls in the city where daily sales occur for various products. Management is facing issues with decision-making due to the lack of integrated data. The objective of this assignment is to design a Dimensional Model (Data Warehouse) system to quickly aid decision-making and calculate Return on Investment (ROI).

## What's in this Assignment
This project models a **Star Schema** to analyze the performance and growth metrics for X-Mart.
It includes:
- **Fact Table**: `FactProductSales` which records quantifiable sales measures like Quantity, Total Amount, and Actual Cost.
- **Dimension Tables**: `DimDate`, `DimTime`, `DimProduct`, `DimCustomer`, `DimStores`, and `DimSalesPerson` to provide context and filtering for sales data.
- **Analytical Queries (OLAP)**: Specific SQL queries to answer key business questions such as:
  - Daily, weekly, monthly, quarterly profit of each store.
  - Location-wise product demand.
  - Identification of best sales days and peak sales time bands.
  - Weekday vs weekend sales trends.
  - KPI comparisons over week, month, and year.

The file `schema.sql` contains the complete database creation script, dimension and fact table definitions, sample data, and all analytical queries as required by the assignment instructions.

## Step-by-Step Guide to Run the Project

1. **Open pgAdmin**
   - Launch pgAdmin 4 and connect to your PostgreSQL server.
   
2. **Open the Query Tool**
   - Right-click on your default PostgreSQL database (e.g., `postgres`) and select **Query Tool**.

3. **Run the SQL Script**
   - Open the `schema.sql` file in the Query Tool (File -> Open).
   - Alternatively, you can copy the contents of `schema.sql` and paste them into the Query Tool.
   - Press the **Execute/Refresh** button (or `F5`). This script will:
     - Create the `xmart_dw` database.
     - Connect to `xmart_dw`.
     - Create all the necessary tables (Star Schema).
     - Populate the tables with mock sample data.
     - Execute all 9 analytical queries.

4. **View the Results**
   - Due to pgAdmin behavior, running the whole script might only show the output of the very last query in the Data Output panel.
   - **Tip**: To view the results of each specific question, highlight just the `SELECT` block for that query and press the **Execute** button.
