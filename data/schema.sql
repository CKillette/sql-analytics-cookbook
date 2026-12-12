-- Schema for the synthetic e-commerce dataset (SQLite)

CREATE TABLE products (
    product_id  INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,
    category    TEXT NOT NULL,
    unit_price  REAL NOT NULL
);

CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    signup_date  TEXT NOT NULL,          -- ISO date, YYYY-MM-DD
    region       TEXT NOT NULL,
    channel      TEXT NOT NULL           -- acquisition channel
);

CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date   TEXT NOT NULL,          -- ISO date
    status       TEXT NOT NULL           -- completed | returned | cancelled
);

CREATE TABLE order_items (
    order_id    INTEGER NOT NULL REFERENCES orders(order_id),
    product_id  INTEGER NOT NULL REFERENCES products(product_id),
    quantity    INTEGER NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date     ON orders(order_date);
