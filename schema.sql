-- Startup Financial Analytics Database
-- Run this first to create the tables

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT,
    industry TEXT,
    location TEXT
);

CREATE TABLE sales (
    sale_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    amount DECIMAL(10,2),
    sale_date DATE,
    FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE expenses (
    expense_id INTEGER PRIMARY KEY,
    department TEXT,
    category TEXT,
    amount DECIMAL(10,2),
    expense_date DATE
);

CREATE TABLE invoices (
    invoice_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    amount DECIMAL(10,2),
    due_date DATE,
    status TEXT,
    FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    invoice_id INTEGER,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY(invoice_id) REFERENCES invoices(invoice_id)
);
