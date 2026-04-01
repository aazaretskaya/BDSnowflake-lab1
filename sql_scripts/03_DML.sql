-- ====================================================
-- 03_DML.sql – заполнение нормализованных таблиц из mock_data
-- ====================================================

-- 1. Страны
INSERT INTO dim_country (country_name)
SELECT DISTINCT customer_country FROM mock_data WHERE customer_country IS NOT NULL
UNION
SELECT DISTINCT seller_country FROM mock_data WHERE seller_country IS NOT NULL
UNION
SELECT DISTINCT store_country FROM mock_data WHERE store_country IS NOT NULL
UNION
SELECT DISTINCT supplier_country FROM mock_data WHERE supplier_country IS NOT NULL
ON CONFLICT (country_name) DO NOTHING;

-- 2. Города
INSERT INTO dim_city (city_name, country_id)
SELECT DISTINCT
    city_name,
    c.country_id
FROM (
    SELECT DISTINCT store_city AS city_name, store_country AS country_name FROM mock_data WHERE store_city IS NOT NULL
    UNION
    SELECT DISTINCT supplier_city, supplier_country FROM mock_data WHERE supplier_city IS NOT NULL
) AS cities
JOIN dim_country c ON c.country_name = cities.country_name
ON CONFLICT (city_name, country_id) DO NOTHING;

-- 3. Типы питомцев
INSERT INTO dim_pet_type (pet_type_name)
SELECT DISTINCT customer_pet_type
FROM mock_data
WHERE customer_pet_type IS NOT NULL
ON CONFLICT (pet_type_name) DO NOTHING;

-- 4. Покупатели
INSERT INTO dim_customer (
    customer_id, first_name, last_name, age, email, postal_code,
    pet_name, pet_breed, country_id, pet_type_id
)
SELECT DISTINCT
    m.sale_customer_id,
    m.customer_first_name,
    m.customer_last_name,
    m.customer_age,
    m.customer_email,
    m.customer_postal_code,
    m.customer_pet_name,
    m.customer_pet_breed,
    c.country_id,
    pt.pet_type_id
FROM mock_data m
LEFT JOIN dim_country c ON c.country_name = m.customer_country
LEFT JOIN dim_pet_type pt ON pt.pet_type_name = m.customer_pet_type
WHERE m.sale_customer_id IS NOT NULL
ON CONFLICT (customer_id) DO NOTHING;

-- 5. Продавцы
INSERT INTO dim_seller (seller_id, first_name, last_name, email, postal_code, country_id)
SELECT DISTINCT
    m.sale_seller_id,
    m.seller_first_name,
    m.seller_last_name,
    m.seller_email,
    m.seller_postal_code,
    c.country_id
FROM mock_data m
LEFT JOIN dim_country c ON c.country_name = m.seller_country
WHERE m.sale_seller_id IS NOT NULL
ON CONFLICT (seller_id) DO NOTHING;

-- 6. Поставщики
INSERT INTO dim_supplier (name, contact, email, phone, address, city_id)
SELECT DISTINCT
    m.supplier_name,
    m.supplier_contact,
    m.supplier_email,
    m.supplier_phone,
    m.supplier_address,
    ci.city_id
FROM mock_data m
LEFT JOIN dim_city ci ON ci.city_name = m.supplier_city
WHERE m.supplier_name IS NOT NULL;

-- 7. Магазины
INSERT INTO dim_store (name, location, state, phone, email, city_id)
SELECT DISTINCT
    m.store_name,
    m.store_location,
    m.store_state,
    m.store_phone,
    m.store_email,
    ci.city_id
FROM mock_data m
LEFT JOIN dim_city ci ON ci.city_name = m.store_city
WHERE m.store_name IS NOT NULL;

-- 8. Категории товаров
INSERT INTO dim_category (product_category, pet_category)
SELECT DISTINCT
    product_category,
    pet_category
FROM mock_data
WHERE product_category IS NOT NULL OR pet_category IS NOT NULL
ON CONFLICT (product_category, pet_category) DO NOTHING;

-- 9. Товары
INSERT INTO dim_product (
    product_id, name, category_id, price, weight, color, size,
    brand, material, description, rating, reviews, release_date, expiry_date
)
SELECT DISTINCT ON (m.sale_product_id)
    m.sale_product_id,
    m.product_name,
    c.category_id,
    m.product_price,
    m.product_weight,
    m.product_color,
    m.product_size,
    m.product_brand,
    m.product_material,
    m.product_description,
    m.product_rating,
    m.product_reviews,
    m.product_release_date,
    m.product_expiry_date
FROM mock_data m
LEFT JOIN dim_category c
    ON c.product_category = m.product_category
   AND (c.pet_category = m.pet_category OR (c.pet_category IS NULL AND m.pet_category IS NULL))
WHERE m.sale_product_id IS NOT NULL
ORDER BY m.sale_product_id, m.id
ON CONFLICT (product_id) DO NOTHING;

-- 10. Факты
INSERT INTO sales_fact (
    sale_date, customer_id, seller_id, supplier_id, store_id,
    product_id, quantity, total_price
)
SELECT
    m.sale_date,
    m.sale_customer_id,
    m.sale_seller_id,
    s.supplier_id,
    st.store_id,
    m.sale_product_id,
    m.sale_quantity,
    m.sale_total_price
FROM mock_data m
LEFT JOIN dim_supplier s ON
    s.name = m.supplier_name
    AND (s.contact = m.supplier_contact OR (s.contact IS NULL AND m.supplier_contact IS NULL))
    AND (s.email = m.supplier_email OR (s.email IS NULL AND m.supplier_email IS NULL))
    AND (s.phone = m.supplier_phone OR (s.phone IS NULL AND m.supplier_phone IS NULL))
    AND (s.address = m.supplier_address OR (s.address IS NULL AND m.supplier_address IS NULL))
LEFT JOIN dim_store st ON
    st.name = m.store_name
    AND (st.location = m.store_location OR (st.location IS NULL AND m.store_location IS NULL))
    AND (st.state = m.store_state OR (st.state IS NULL AND m.store_state IS NULL))
    AND (st.phone = m.store_phone OR (st.phone IS NULL AND m.store_phone IS NULL))
    AND (st.email = m.store_email OR (st.email IS NULL AND m.store_email IS NULL))
WHERE m.sale_customer_id IS NOT NULL
  AND m.sale_seller_id IS NOT NULL
  AND m.sale_product_id IS NOT NULL;