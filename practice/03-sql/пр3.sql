-- блок 1
-- 1.1. Аксессуары с ценой 1000–3000
SELECT product_id, title, list_price
FROM p18_practice.products
WHERE category = 'Аксессуары'
  AND list_price BETWEEN 1000 AND 3000
ORDER BY list_price, product_id;

-- 1.2. Клиенты из Москвы/СПб, имя содержит «а»
SELECT customer_id, name, city
FROM p18_practice.customers
WHERE city IN ('Москва', 'Санкт-Петербург')
  AND name ILIKE '%а%'
ORDER BY customer_id;

-- 1.3. Клиенты без email
SELECT customer_id, name,
       COALESCE(email, 'Не указан') AS email_display
FROM p18_practice.customers
WHERE email IS NULL
ORDER BY customer_id;

-- 1.4. Классификация цены
SELECT product_id, title,
    CASE
        WHEN list_price >= 15000 THEN 'Дорогой'
        WHEN list_price >= 3000  THEN 'Средний'
        ELSE 'Бюджетный'
    END AS price_group
FROM p18_practice.products
ORDER BY product_id;

-- 1.5. Вторая страница каталога (пропустить 2, вернуть 2)
SELECT product_id, title, list_price
FROM p18_practice.products
ORDER BY list_price DESC, product_id ASC
LIMIT 2 OFFSET 2;

--блок 2
-- 2.1. Общая статистика заказов
SELECT
    COUNT(*) AS order_count,
    COUNT(DISTINCT customer_id) AS customer_count,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order
FROM p18_practice.orders;

-- 2.2. Выручка по оплаченным заказам
SELECT o.order_id,
       SUM(oi.quantity * oi.sale_price) AS revenue
FROM p18_practice.orders o
JOIN p18_practice.order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'paid'
GROUP BY o.order_id
ORDER BY o.order_id;

-- 2.3. Активные покупатели (≥2 оплаченных заказов)
SELECT c.customer_id, c.name, COUNT(o.order_id) AS paid_count
FROM p18_practice.customers c
JOIN p18_practice.orders o ON c.customer_id = o.customer_id
WHERE o.status = 'paid'
GROUP BY c.customer_id, c.name
HAVING COUNT(o.order_id) >= 2
ORDER BY c.customer_id;

-- 2.4. Товары, включая непроданные
SELECT
    p.product_id,
    p.title,
    SUM(CASE WHEN o.status = 'paid' THEN oi.quantity ELSE 0 END) AS units_sold,
    SUM(CASE WHEN o.status = 'paid' THEN oi.quantity * oi.sale_price ELSE 0 END) AS revenue
FROM p18_practice.products p
LEFT JOIN p18_practice.order_items oi ON p.product_id = oi.product_id
LEFT JOIN p18_practice.orders o ON oi.order_id = o.order_id
GROUP BY p.product_id, p.title
ORDER BY p.product_id;

--блок 3
CREATE ROLE p18_analyst NOLOGIN;
CREATE ROLE p18_manager NOLOGIN;

GRANT USAGE ON SCHEMA p18_practice TO p18_analyst, p18_manager;

GRANT SELECT ON ALL TABLES IN SCHEMA p18_practice TO p18_analyst;

GRANT SELECT ON ALL TABLES IN SCHEMA p18_practice TO p18_manager;
GRANT INSERT, UPDATE ON p18_practice.orders TO p18_manager;
GRANT INSERT, UPDATE ON p18_practice.order_items TO p18_manager;

REVOKE ALL ON SCHEMA p18_practice FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA p18_practice FROM PUBLIC;

SELECT
    has_table_privilege('p18_analyst', 'p18_practice.orders', 'SELECT') AS analyst_select,
    has_table_privilege('p18_analyst', 'p18_practice.orders', 'UPDATE') AS analyst_update,
    has_table_privilege('p18_manager', 'p18_practice.orders', 'UPDATE') AS manager_update,
    has_table_privilege('p18_manager', 'p18_practice.products', 'UPDATE') AS manager_products_update;

REVOKE UPDATE ON p18_practice.orders FROM p18_manager;

SELECT
    has_table_privilege('p18_manager', 'p18_practice.orders', 'SELECT') AS can_read,
    has_table_privilege('p18_manager', 'p18_practice.orders', 'INSERT') AS can_insert,
    has_table_privilege('p18_manager', 'p18_practice.orders', 'UPDATE') AS can_update,
    has_table_privilege('p18_manager', 'p18_practice.orders', 'DELETE') AS can_delete;

