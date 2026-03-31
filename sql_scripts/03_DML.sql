-- ====================================================
-- 03_normalize.sql – заполнение нормализованных таблиц из mock_data
-- ====================================================

-- 1. Покупатели
INSERT INTO dim_customer (
    customer_id, first_name, last_name, age, email, country, postal_code,
    pet_type, pet_name, pet_breed
)
SELECT DISTINCT
    sale_customer_id,
    customer_first_name,
    customer_last_name,
    customer_age,
    customer_email,
    customer_country,
    customer_postal_code,
    customer_pet_type,
    customer_pet_name,
    customer_pet_breed
FROM mock_data
WHERE sale_customer_id IS NOT NULL
ON CONFLICT (customer_id) DO NOTHING;

-- 2. Продавцы
INSERT INTO dim_seller (seller_id, first_name, last_name, email, country, postal_code)
SELECT DISTINCT
    sale_seller_id,
    seller_first_name,
    seller_last_name,
    seller_email,
    seller_country,
    seller_postal_code
FROM mock_data
WHERE sale_seller_id IS NOT NULL
ON CONFLICT (seller_id) DO NOTHING;

-- 3. Поставщики
INSERT INTO dim_supplier (name, contact, email, phone, address, city, country)
SELECT DISTINCT
    supplier_name,
    supplier_contact,
    supplier_email,
    supplier_phone,
    supplier_address,
    supplier_city,
    supplier_country
FROM mock_data
WHERE supplier_name IS NOT NULL;

-- 4. Магазины
INSERT INTO dim_store (name, location, city, state, country, phone, email)
SELECT DISTINCT
    store_name,
    store_location,
    store_city,
    store_state,
    store_country,
    store_phone,
    store_email
FROM mock_data
WHERE store_name IS NOT NULL;

-- 5. Категории товаров
INSERT INTO dim_category (product_category, pet_category)
SELECT DISTINCT
    product_category,
    pet_category
FROM mock_data
WHERE product_category IS NOT NULL OR pet_category IS NOT NULL
ON CONFLICT (product_category, pet_category) DO NOTHING;

-- 6. Товары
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

-- 7. Факты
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
    AND (s.city = m.supplier_city OR (s.city IS NULL AND m.supplier_city IS NULL))
    AND (s.country = m.supplier_country OR (s.country IS NULL AND m.supplier_country IS NULL))
LEFT JOIN dim_store st ON
    st.name = m.store_name
    AND (st.location = m.store_location OR (st.location IS NULL AND m.store_location IS NULL))
    AND (st.city = m.store_city OR (st.city IS NULL AND m.store_city IS NULL))
    AND (st.state = m.store_state OR (st.state IS NULL AND m.store_state IS NULL))
    AND (st.country = m.store_country OR (st.country IS NULL AND m.store_country IS NULL))
    AND (st.phone = m.store_phone OR (st.phone IS NULL AND m.store_phone IS NULL))
    AND (st.email = m.store_email OR (st.email IS NULL AND m.store_email IS NULL))
WHERE m.sale_customer_id IS NOT NULL
  AND m.sale_seller_id IS NOT NULL
  AND m.sale_product_id IS NOT NULL;