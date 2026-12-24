-- 01_schema.sql: create empty tables for the clean Olist data
USE olist;

DROP TABLE IF EXISTS orders, customers, items, payments, reviews, products, sellers, geolocation;

CREATE TABLE orders (
    order_id                       VARCHAR(32) PRIMARY KEY,
    customer_id                    VARCHAR(32),
    order_status                   VARCHAR(20),
    order_purchase_timestamp       DATETIME,
    order_approved_at              DATETIME NULL,
    order_delivered_carrier_date   DATETIME NULL,
    order_delivered_customer_date  DATETIME NULL,
    order_estimated_delivery_date  DATETIME
);

CREATE TABLE customers (
    customer_id               VARCHAR(32) PRIMARY KEY,
    customer_unique_id        VARCHAR(32),
    customer_zip_code_prefix  CHAR(5),
    customer_city             VARCHAR(100),
    customer_state            CHAR(2)
);

CREATE TABLE items (
    order_id             VARCHAR(32),
    order_item_id        INT,
    product_id           VARCHAR(32),
    seller_id            VARCHAR(32),
    shipping_limit_date  DATETIME,
    price                DECIMAL(10,2),
    freight_value        DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE payments (
    order_id              VARCHAR(32),
    payment_sequential    INT,
    payment_type          VARCHAR(20),
    payment_installments  INT,
    payment_value         DECIMAL(10,2),
    INDEX (order_id)
);

CREATE TABLE reviews (
    review_id                VARCHAR(32),
    order_id                 VARCHAR(32) PRIMARY KEY,
    review_score             TINYINT,
    review_comment_title     VARCHAR(255) NULL,
    review_comment_message   TEXT NULL,
    review_creation_date     DATETIME,
    review_answer_timestamp  DATETIME
);

CREATE TABLE products (
    product_id                     VARCHAR(32) PRIMARY KEY,
    product_category_name          VARCHAR(100) NULL,
    product_name_length            INT NULL,
    product_description_length     INT NULL,
    product_photos_qty             INT NULL,
    product_weight_g               INT NULL,
    product_length_cm              INT NULL,
    product_height_cm              INT NULL,
    product_width_cm               INT NULL,
    product_category_name_english  VARCHAR(100)
);

CREATE TABLE sellers (
    seller_id               VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix  CHAR(5),
    seller_city             VARCHAR(100),
    seller_state            CHAR(2)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix  CHAR(5) PRIMARY KEY,
    lat    DOUBLE,
    lng    DOUBLE,
    state  CHAR(2)
);