--CREATE DATABASE ecommerce_project 
--  TEMPLATE template0
--  OWNER postgres
--  ENCODING 'UTF8'
--  LC_COLLATE 'en_US.UTF-8'
--  LC_CTYPE 'en_US.UTF-8';

drop table if exists categories CASCADE;
drop table if exists suppliers CASCADE;
drop table if exists suppliers_specialization CASCADE;
drop table if exists products CASCADE;
drop table if exists customers_scd CASCADE;
drop table if exists orders CASCADE;
drop table if exists order_items CASCADE;
drop table if exists customers_history CASCADE;

-- 1. Справочник категорий
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- 2. Поставщики
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL UNIQUE,
    contact_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
);

-- 3. Специализация поставщиков (M:N)
CREATE TABLE suppliers_specialization (
    supplier_id INT NOT NULL,
    specialized_category_id INT NOT NULL,
    PRIMARY KEY (supplier_id, specialized_category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    FOREIGN KEY (specialized_category_id) REFERENCES categories(category_id)
);

-- 4. Товары
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- 5. Клиенты (SCD Type 2)
CREATE TABLE customers_scd (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    registration_datetime TIMESTAMP NOT NULL,
    is_current BOOLEAN NOT NULL DEFAULT TRUE
);

-- Доп условие - у активных пользователей должны быть разные email
CREATE UNIQUE INDEX idx_customers_scd_email_current 
ON customers_scd (email) 
WHERE is_current = TRUE;

-- 6. История аккаунтов клиентов
CREATE TABLE customers_history (
    previous_customer_id INT NOT NULL UNIQUE,
    current_customer_id INT NOT NULL UNIQUE,
    FOREIGN KEY (previous_customer_id) REFERENCES customers_scd(customer_id),
    FOREIGN KEY (current_customer_id) REFERENCES customers_scd(customer_id)
);

-- 7. Заказы
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_datetime TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Processing', 'Shipped', 'Delivered')),
    payment_method VARCHAR(20) NOT NULL CHECK (payment_method IN ('Credit Card', 'PayPal', 'Cash on Delivery')),
    FOREIGN KEY (customer_id) REFERENCES customers_scd(customer_id)
);

-- 8. Позиции заказов
CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    on_sale BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);