-- ====================================================
-- 04_tests.sql – Проверка правильности нормализации
-- ====================================================

-- 1. Проверка количества строк в сырой таблице
-- Ожидаемый результат: 10000 (если все 10 файлов по 1000 строк)
SELECT 'mock_data' AS table_name, COUNT(*) AS row_count FROM mock_data
UNION ALL
SELECT 'sales_fact', COUNT(*) FROM sales_fact;

-- Проверка, что каждая продажа из mock_data имеет соответствующую запись в sales_fact
-- Ожидаемый результат: 0
SELECT 'Missing sales in fact' AS check_name, COUNT(*) AS missing_count
FROM mock_data m
WHERE NOT EXISTS (
    SELECT 1
    FROM sales_fact f
    WHERE f.customer_id = m.sale_customer_id
      AND f.seller_id = m.sale_seller_id
      AND f.product_id = m.sale_product_id
      AND f.sale_date = m.sale_date
      AND f.quantity = m.sale_quantity
      AND f.total_price = m.sale_total_price
);

-- 3. Проверка, что каждый товар имеет категорию (не NULL)
-- Ожидаемый результат: 0
SELECT 'Products without category' AS check_name, COUNT(*) AS count
FROM dim_product
WHERE category_id IS NULL;

-- 4. Проверка целостности внешних ключей в фактах (отсутствие "сирот")
-- Все внешние ключи должны ссылаться на существующие записи в измерениях.
-- Каждый запрос должен вернуть 0.

SELECT 'Orphan customers' AS check_name, COUNT(*) AS orphan_count
FROM sales_fact f
LEFT JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT 'Orphan sellers' AS check_name, COUNT(*) AS orphan_count
FROM sales_fact f
LEFT JOIN dim_seller s ON f.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

SELECT 'Orphan suppliers' AS check_name, COUNT(*) AS orphan_count
FROM sales_fact f
LEFT JOIN dim_supplier s ON f.supplier_id = s.supplier_id
WHERE s.supplier_id IS NULL;

SELECT 'Orphan stores' AS check_name, COUNT(*) AS orphan_count
FROM sales_fact f
LEFT JOIN dim_store st ON f.store_id = st.store_id
WHERE st.store_id IS NULL;

SELECT 'Orphan products' AS check_name, COUNT(*) AS orphan_count
FROM sales_fact f
LEFT JOIN dim_product p ON f.product_id = p.product_id
WHERE p.product_id IS NULL;

-- 4a. Проверка целостности внешних ключей в новых измерениях
SELECT 'Orphan city in stores' AS check_name, COUNT(*) AS orphan_count
FROM dim_store st
LEFT JOIN dim_city c ON st.city_id = c.city_id
WHERE c.city_id IS NULL;

SELECT 'Orphan city in suppliers' AS check_name, COUNT(*) AS orphan_count
FROM dim_supplier s
LEFT JOIN dim_city c ON s.city_id = c.city_id
WHERE c.city_id IS NULL;

SELECT 'Orphan country in customers' AS check_name, COUNT(*) AS orphan_count
FROM dim_customer cu
LEFT JOIN dim_country c ON cu.country_id = c.country_id
WHERE c.country_id IS NULL;

SELECT 'Orphan country in sellers' AS check_name, COUNT(*) AS orphan_count
FROM dim_seller se
LEFT JOIN dim_country c ON se.country_id = c.country_id
WHERE c.country_id IS NULL;

SELECT 'Orphan pet type in customers' AS check_name, COUNT(*) AS orphan_count
FROM dim_customer cu
LEFT JOIN dim_pet_type pt ON cu.pet_type_id = pt.pet_type_id
WHERE cu.pet_type_id IS NOT NULL AND pt.pet_type_id IS NULL;

SELECT 'Orphan city in cities (country missing)' AS check_name, COUNT(*) AS orphan_count
FROM dim_city ci
LEFT JOIN dim_country c ON ci.country_id = c.country_id
WHERE c.country_id IS NULL;

-- 5. Проверка уникальности записей в измерениях (если есть дубликаты)
-- Ожидаемый результат: 0 для каждого запроса
SELECT 'Duplicate customers' AS check_name, COUNT(*) - COUNT(DISTINCT customer_id) AS duplicates
FROM dim_customer;

SELECT 'Duplicate sellers' AS check_name, COUNT(*) - COUNT(DISTINCT seller_id) AS duplicates
FROM dim_seller;

SELECT 'Duplicate products' AS check_name, COUNT(*) - COUNT(DISTINCT product_id) AS duplicates
FROM dim_product;

-- 6. Проверка, что в измерении категорий нет дубликатов пар (product_category, pet_category)
-- Ожидаемый результат: 0
SELECT 'Duplicate categories' AS check_name, COUNT(*) - COUNT(DISTINCT (product_category, pet_category)) AS duplicates
FROM dim_category;

-- 6a. Проверка уникальности в новых измерениях (города, страны, типы питомцев)
SELECT 'Duplicate cities' AS check_name, COUNT(*) - COUNT(DISTINCT (city_name, country_id)) AS duplicates
FROM dim_city;

SELECT 'Duplicate countries' AS check_name, COUNT(*) - COUNT(DISTINCT country_name) AS duplicates
FROM dim_country;

SELECT 'Duplicate pet types' AS check_name, COUNT(*) - COUNT(DISTINCT pet_type_name) AS duplicates
FROM dim_pet_type;

-- 7. Сравнение общей суммы продаж в исходной таблице и в фактах
-- Ожидаемый результат: суммы совпадают
SELECT 
    (SELECT SUM(sale_total_price) FROM mock_data) AS mock_sum,
    (SELECT SUM(total_price) FROM sales_fact) AS fact_sum,
    (SELECT SUM(sale_total_price) FROM mock_data) - (SELECT SUM(total_price) FROM sales_fact) AS diff
FROM (SELECT 1) AS dummy;

-- 8. Сравнение общего количества проданных единиц
SELECT 
    (SELECT SUM(sale_quantity) FROM mock_data) AS mock_qty,
    (SELECT SUM(quantity) FROM sales_fact) AS fact_qty,
    (SELECT SUM(sale_quantity) FROM mock_data) - (SELECT SUM(quantity) FROM sales_fact) AS diff
FROM (SELECT 1) AS dummy;

-- 9. Проверка, что все записи из mock_data представлены в фактах (по основным ключам)
-- Ожидаемый результат: 0
SELECT 'Missing sales in fact' AS check_name, COUNT(*) AS missing_count
FROM mock_data m
LEFT JOIN sales_fact f
    ON m.sale_customer_id = f.customer_id
    AND m.sale_seller_id = f.seller_id
    AND m.sale_product_id = f.product_id
    AND m.sale_date = f.sale_date
    AND m.sale_quantity = f.quantity
    AND m.sale_total_price = f.total_price
WHERE f.sale_id IS NULL;

-- 10. Демонстрация аналитического запроса: топ-5 покупателей по сумме покупок
-- Это не проверка, но показывает работоспособность модели
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(f.total_price) AS total_spent
FROM sales_fact f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
LIMIT 5;

-- 11. Топ-5 продавцов по количеству продаж
SELECT 
    s.first_name || ' ' || s.last_name AS seller_name,
    COUNT(*) AS number_of_sales,
    SUM(f.total_price) AS total_revenue
FROM sales_fact f
JOIN dim_seller s ON f.seller_id = s.seller_id
GROUP BY s.seller_id, s.first_name, s.last_name
ORDER BY number_of_sales DESC
LIMIT 5;

-- 12. Количество продаж по категориям товаров (пример использования снежинки)
SELECT 
    cat.product_category,
    cat.pet_category,
    COUNT(*) AS sales_count,
    SUM(f.total_price) AS total_revenue
FROM sales_fact f
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_category cat ON p.category_id = cat.category_id
GROUP BY cat.product_category, cat.pet_category
ORDER BY total_revenue DESC;

-- 12a. Количество продаж по городам и странам (демонстрация снежинки)
SELECT 
    ctry.country_name,
    city.city_name,
    COUNT(*) AS sales_count,
    SUM(f.total_price) AS total_revenue
FROM sales_fact f
JOIN dim_store st ON f.store_id = st.store_id
JOIN dim_city city ON st.city_id = city.city_id
JOIN dim_country ctry ON city.country_id = ctry.country_id
GROUP BY ctry.country_name, city.city_name
ORDER BY total_revenue DESC
LIMIT 10;

-- 13. Проверка, что все записи в dim_product имеют корректные ссылки на категории
-- Ожидаемый результат: 0
SELECT 'Products without valid category' AS check_name, COUNT(*) AS invalid
FROM dim_product p
LEFT JOIN dim_category c ON p.category_id = c.category_id
WHERE c.category_id IS NULL;

-- 14. Проверка, что в таблице фактов нет NULL в обязательных полях (кроме возможно суррогатного ключа sale_id)
-- Ожидаемый результат: 0 для каждого поля
SELECT 'NULL in customer_id' AS check_name, COUNT(*) AS null_count
FROM sales_fact WHERE customer_id IS NULL
UNION ALL
SELECT 'NULL in seller_id', COUNT(*) FROM sales_fact WHERE seller_id IS NULL
UNION ALL
SELECT 'NULL in product_id', COUNT(*) FROM sales_fact WHERE product_id IS NULL
UNION ALL
SELECT 'NULL in quantity', COUNT(*) FROM sales_fact WHERE quantity IS NULL
UNION ALL
SELECT 'NULL in total_price', COUNT(*) FROM sales_fact WHERE total_price IS NULL;
