-- Star schema design for the softcart database. One fact row is one order.
BEGIN;

CREATE TABLE "softcartDimDate" (
    dateid INTEGER PRIMARY KEY,
    date DATE NOT NULL UNIQUE,
    year SMALLINT NOT NULL,
    quarter SMALLINT NOT NULL CHECK (quarter BETWEEN 1 AND 4),
    quartername VARCHAR(2) NOT NULL,
    month SMALLINT NOT NULL CHECK (month BETWEEN 1 AND 12),
    monthname VARCHAR(9) NOT NULL,
    day SMALLINT NOT NULL CHECK (day BETWEEN 1 AND 31),
    weekday SMALLINT NOT NULL CHECK (weekday BETWEEN 1 AND 7),
    weekdayname VARCHAR(9) NOT NULL
);

CREATE TABLE "softcartDimCategory" (
    categoryid INTEGER PRIMARY KEY,
    category VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE "softcartDimItem" (
    itemid INTEGER PRIMARY KEY,
    item VARCHAR(100) NOT NULL
);

CREATE TABLE "softcartDimCountry" (
    countryid INTEGER PRIMARY KEY,
    country VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE "softcartFactSales" (
    orderid INTEGER PRIMARY KEY,
    dateid INTEGER NOT NULL REFERENCES "softcartDimDate" (dateid),
    categoryid INTEGER NOT NULL REFERENCES "softcartDimCategory" (categoryid),
    itemid INTEGER NOT NULL REFERENCES "softcartDimItem" (itemid),
    countryid INTEGER NOT NULL REFERENCES "softcartDimCountry" (countryid),
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

COMMIT;
