-- First five rows of each loaded staging table.
SELECT * FROM "DimDate" ORDER BY dateid LIMIT 5;
SELECT * FROM "DimCategory" ORDER BY categoryid LIMIT 5;
SELECT * FROM "DimCountry" ORDER BY countryid LIMIT 5;
SELECT * FROM "FactSales" ORDER BY orderid LIMIT 5;
