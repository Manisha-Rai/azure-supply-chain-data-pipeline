-- ============================================
-- DataCo Supply Chain - Synapse Serverless SQL
-- Transformation Scripts
-- ============================================

-- Step 1: Create database
CREATE DATABASE supply_chain_db;
-- (Switch to supply_chain_db before running the next statements)

-- Step 2: Create external data source pointing to Processed container
CREATE EXTERNAL DATA SOURCE ProcessedDataSource
WITH (
    LOCATION = 'https://manishadatalake01.dfs.core.windows.net/sales-data/Processed/'
);

-- Step 3: Create external file format (Parquet)
CREATE EXTERNAL FILE FORMAT ParquetFormat
WITH (
    FORMAT_TYPE = PARQUET
);

-- Step 4: CETAS - Create cleaned, curated external table from raw CSV
CREATE EXTERNAL TABLE CleanedSupplyChainData_Final
WITH (
    LOCATION = 'cleaned_supply_chain_final/',
    DATA_SOURCE = ProcessedDataSource,
    FILE_FORMAT = ParquetFormat
)
AS
SELECT
    [Type] AS Payment_Type,
    [Days for shipping (real)] AS Days_Shipping_Actual,
    [Days for shipment (scheduled)] AS Days_Shipping_Scheduled,
    [Benefit per order],
    [Sales per customer],
    [Delivery Status],
    [Late_delivery_risk],
    [Category Id],
    [Category Name],
    [Customer City],
    [Customer Country],
    [Customer Id],
    [Customer Segment],
    [Customer State],
    [Department Id],
    [Department Name],
    [Latitude],
    [Longitude],
    [Market],
    [Order City],
    [Order Country],
    [Order Customer Id],
    [order date (DateOrders)] AS Order_Date,
    [Order Id],
    [Order Item Cardprod Id],
    [Order Item Discount],
    [Order Item Discount Rate],
    [Order Item Id],
    [Order Item Product Price],
    [Order Item Profit Ratio],
    [Order Item Quantity],
    [Sales],
    [Order Item Total],
    [Order Profit Per Order],
    [Order Region],
    [Order State],
    [Order Status],
    [Order Zipcode],
    [Product Card Id],
    [Product Category Id],
    [Product Name],
    [Product Price],
    [Product Status],
    [shipping date (DateOrders)] AS Shipping_Date,
    [Shipping Mode]
FROM
    OPENROWSET(
        BULK 'https://manishadatalake01.dfs.core.windows.net/sales-data/Raw/DataCoSupplyChainDataset.csv',
        FORMAT = 'CSV',
        PARSER_VERSION = '2.0',
        HEADER_ROW = TRUE
    ) AS [raw_data];

-- Step 5: Verification queries
SELECT COUNT(*) AS Total_Rows FROM CleanedSupplyChainData_Final;

SELECT TOP 10 * FROM CleanedSupplyChainData_Final;

-- ============================================
-- Analysis Queries (used to explore the dataset)
-- ============================================

-- Region-wise total sales
SELECT
    [Order Region],
    COUNT(*) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    AVG(Sales) AS Avg_Sales_Per_Order
FROM CleanedSupplyChainData_Final
GROUP BY [Order Region]
ORDER BY Total_Sales DESC;

-- Delivery delay by shipping mode
SELECT
    [Shipping Mode],
    AVG(Days_Shipping_Actual - Days_Shipping_Scheduled) AS Avg_Delay_Days,
    COUNT(*) AS Total_Orders
FROM CleanedSupplyChainData_Final
GROUP BY [Shipping Mode]
ORDER BY Avg_Delay_Days DESC;

-- Late delivery risk percentage by category
SELECT
    [Category Name],
    COUNT(*) AS Total_Orders,
    SUM(CAST(Late_delivery_risk AS INT)) AS Late_Orders,
    CAST(SUM(CAST(Late_delivery_risk AS INT)) AS FLOAT) / COUNT(*) * 100 AS Late_Risk_Percentage
FROM CleanedSupplyChainData_Final
GROUP BY [Category Name]
ORDER BY Late_Risk_Percentage DESC;
