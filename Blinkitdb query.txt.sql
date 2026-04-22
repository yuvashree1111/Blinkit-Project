CREATE DATABASE blinkitdb;
USE blinkitdb;

CREATE TABLE blinkit_data(  
    Fat_Content VARCHAR(255),
    Item_Identifier VARCHAR(255),
    Item_Type VARCHAR(255),
    Outlet_Establishment_Year INT,
    Outlet_Identifier VARCHAR(255),
    Outlet_Location_Type VARCHAR(255),
    Outlet_Size VARCHAR(255),
    Outlet_Type VARCHAR(255),
    Item_Visibility FLOAT,
    Item_Weight FLOAT,
    Sales INT,
    Rating FLOAT
);

 

SELECT COUNT(*) From blinkit_data;
SELECT * FROM blinkit_data; 

UPDATE blinkit_data 
SET 
Fat_Content='Low Fat' WHERE Fat_Content='LF' OR Fat_Content='low fat';   

UPDATE blinkit_data 
SET 
Fat_Content='Regular' WHERE Fat_Content='reg';

--total sales
 SELECT SUM(Sales) As Total_Sales FROM blinkit_data;
 --total sales in million
 
 SELECT CAST(SUM(Sales)/1000000 AS Decimal(10,2)) AS Total_Sales_in_Million 
FROM blinkit_data
WHERE Outlet_Establishment_Year=2022;

SELECT CAST(AVG(Sales) AS DECIMAL(10,1)) AS Average_Sales 
FROM blinkit_data
WHERE Outlet_Establishment_Year=2022;

SELECT COUNT(*) AS No_of_Items 
FROM blinkit_data
WHERE Outlet_Establishment_Year=2022;

SELECT CAST(AVG(Rating) AS DECIMAL(10,2)) AS Average_Rating 
FROM blinkit_data;

/*Business Requirement--Granular level analysis of sales and ratings based on item type and outlet type*/
--Total sales by Fat content
SELECT Fat_Content,SUM(Sales) AS Total_Sales
FROM blinkit_data
GROUP BY Fat_Content
ORDER BY Total_Sales DESC;

ORDER BY Total_Sales_Thousands DESC;
SELECT Fat_Content,
  CAST(SUM(Sales)/1000 AS DECIMAL(10,2)) AS Total_Sales_Thousands,
  CAST(AVG(Sales) AS DECIMAL(10,1)) AS AVG_Sales,
  COUNT(*) AS No_of_Items,
  CAST(AVG(Rating) AS DECIMAL(10,2)) AS Average_Rating
FROM blinkit_data
GROUP BY Fat_Content
ORDER BY Total_Sales_Thousands DESC;

-Total sales by item type
SELECT Item_Type, SUM(Sales) AS Total_Sales
FROM blinkit_data 
GROUP BY Item_Type
ORDER BY Total_Sales DESC ;

SELECT Item_Type,
  CAST(SUM(Sales) AS DECIMAL(10,2)) AS Total_Sales,
  CAST(AVG(Sales) AS DECIMAL(10,1)) AS AVG_Sales,
  COUNT(*) AS No_of_Items,
  CAST(AVG(Rating) AS DECIMAL(10,2)) AS Average_Rating
FROM blinkit_data
GROUP BY Item_Type
ORDER BY Total_Sales DESC;

--Fat content by outlet for total sales
SELECT Outlet_Location_Type,Fat_Content, SUM(SALES) 
FROM blinkit_data 
GROUP BY Outlet_Location_Type ,Fat_Content;

SELECT Outlet_Location_Type,Fat_Content,
  CAST(SUM(Sales) AS DECIMAL(10,2)) AS Total_Sales,
  CAST(AVG(Sales) AS DECIMAL(10,1)) AS AVG_Sales,
  COUNT(*) AS No_of_Items,
  CAST(AVG(Rating) AS DECIMAL(10,2)) AS Average_Rating
FROM blinkit_data
GROUP BY Outlet_Location_Type,Fat_Content
ORDER BY Total_Sales DESC;

--This is for SQL Server where PIVOT is not supporting for MariaDB
SELECT Outlet_Location_Type, 
       ISNULL([Low  Fat], 0) AS Low_Fat, 
       ISNULL([Regular], 0) AS Regular
FROM 
(
    SELECT Outlet_Location_Type, Item_Fat_Content, 
           CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales
    FROM blinkit_data
    GROUP BY Outlet_Location_Type, Item_Fat_Content
) AS SourceTable
PIVOT 
(
    SUM(Total_Sales) 
    FOR Item_Fat_Content IN ([Low Fat], [Regular])
) AS PivotTable
ORDER BY Outlet_Location_Type;
--FOR MariaDB server we can use below query
SELECT 
    Outlet_Location_Type,
    SUM(CASE 
            WHEN Fat_Content = 'Low Fat' THEN Sales 
            ELSE 0 
        END) AS Low_Fat,
    SUM(CASE 
            WHEN Fat_Content = 'Regular' THEN Sales 
            ELSE 0 
        END) AS Regular
FROM blinkit_data
GROUP BY Outlet_Location_Type
ORDER BY Outlet_Location_Type;

--Total Sales by Outlet Establishment
SELECT Outlet_Establishment_Year, SUM(SALES) AS Total_Sales
FROM blinkit_data 
GROUP BY Outlet_Establishment_Year
ORDER BY Outlet_Establishment_Year;

SELECT Outlet_Establishment_Year,
  CAST(SUM(Sales) AS DECIMAL(10,2)) AS Total_Sales,
  CAST(AVG(Sales) AS DECIMAL(10,1)) AS Avg_Sales,
  COUNT(*) AS No_of_Items,
  CAST(AVG(Rating)  AS DECIMAL(10,2)) AS Avg_Rating
FROM blinkit_data
GROUP BY Outlet_Establishment_Year
ORDER BY Outlet_Establishment_Year;

---Chart's Requirements
--Percentage of sales by outlet size
SELECT 
    Outlet_Size, 
    CAST(SUM(Sales) AS DECIMAL(10,2)) AS Total_Sales,
    CAST((SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage
FROM blinkit_data
GROUP BY Outlet_Size
ORDER BY Total_Sales DESC;

--Sales by outlet loc
SELECT Outlet_Location_Type,
  CAST(SUM(Sales) AS DECIMAL(10,2)) AS Total_Sales,
  CAST((SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage,
  CAST(AVG(Sales) AS DECIMAL(10,1)) AS Avg_Sales,
  COUNT(*) AS No_of_Items,
  CAST(AVG(Rating)  AS DECIMAL(10,2)) AS Avg_Rating
FROM blinkit_data
GROUP BY Outlet_Location_Type
ORDER BY Outlet_Location_Type;

--All metrics by outlet typw
SELECT Outlet_Type,
  CAST(SUM(Sales) AS DECIMAL(10,2)) AS Total_Sales,
  CAST((SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage,
  CAST(AVG(Sales) AS DECIMAL(10,1)) AS Avg_Sales,
  COUNT(*) AS No_of_Items,
  CAST(AVG(Rating)  AS DECIMAL(10,2)) AS Avg_Rating
FROM blinkit_data
GROUP BY Outlet_Type
ORDER BY Total_Sales DESC; 