-- Aggregations on the staging database. An empty label means "all values".

\echo 'Grouping sets: total sales by country, by category, and overall'
SELECT country, category, SUM(amount) AS totalsales
FROM "FactSales"
JOIN "DimCountry" USING (countryid)
JOIN "DimCategory" USING (categoryid)
GROUP BY GROUPING SETS ((country), (category), ())
ORDER BY GROUPING(country, category), country, category;

\echo 'Rollup: total sales by year and country, with yearly and overall totals'
SELECT year, country, SUM(amount) AS totalsales
FROM "FactSales"
JOIN "DimDate" USING (dateid)
JOIN "DimCountry" USING (countryid)
GROUP BY ROLLUP (year, country)
ORDER BY year, country;

\echo 'Cube: average sale by year and country, in every combination'
SELECT year, country, ROUND(AVG(amount), 2) AS averagesales
FROM "FactSales"
JOIN "DimDate" USING (dateid)
JOIN "DimCountry" USING (countryid)
GROUP BY CUBE (year, country)
ORDER BY year, country;
