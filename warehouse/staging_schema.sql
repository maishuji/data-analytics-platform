-- Improved schema for the staging database, matching the supplied CSV files.
-- The course script cannot run as supplied: it has no statement separators and
-- declares "Ordered" but uses orderid as the primary key.
BEGIN;

CREATE TABLE "DimDate" (
    dateid INTEGER PRIMARY KEY,
    date DATE NOT NULL,
    year INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    quartername VARCHAR(50) NOT NULL,
    month INTEGER NOT NULL,
    monthname VARCHAR(50) NOT NULL,
    day INTEGER NOT NULL,
    weekday INTEGER NOT NULL,
    weekdayname VARCHAR(50) NOT NULL
);

CREATE TABLE "DimCategory" (
    categoryid INTEGER PRIMARY KEY,
    category VARCHAR(50) NOT NULL
);

CREATE TABLE "DimCountry" (
    countryid INTEGER PRIMARY KEY,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE "FactSales" (
    orderid INTEGER PRIMARY KEY,
    dateid INTEGER NOT NULL REFERENCES "DimDate" (dateid),
    countryid INTEGER NOT NULL REFERENCES "DimCountry" (countryid),
    categoryid INTEGER NOT NULL REFERENCES "DimCategory" (categoryid),
    amount INTEGER NOT NULL
);

COMMIT;
