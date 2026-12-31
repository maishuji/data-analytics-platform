-- The course spells the last column "timeestamp".
-- MySQL has no price or timestamp, so synchronized rows get these defaults.
CREATE TABLE sales_data (
    rowid integer PRIMARY KEY,
    product_id integer NOT NULL,
    customer_id integer NOT NULL,
    price decimal DEFAULT 0.0 NOT NULL,
    quantity integer NOT NULL,
    timeestamp timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);
