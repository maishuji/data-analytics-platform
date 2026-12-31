-- PostgreSQL's equivalent of a Db2 materialized query table (MQT).
-- After loading new sales, run: REFRESH MATERIALIZED VIEW total_sales_per_country;
CREATE MATERIALIZED VIEW total_sales_per_country AS
SELECT country, SUM(amount) AS total_sales
FROM "FactSales"
JOIN "DimCountry" USING (countryid)
GROUP BY country;

SELECT * FROM total_sales_per_country ORDER BY total_sales DESC;
