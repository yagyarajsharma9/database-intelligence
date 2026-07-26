#!/usr/bin/env python3
"""
E-Commerce Database Data Generator
Generates 10,000+ realistic records for the e-commerce schema
Includes: Views, Functions, Stored Procedures
"""

import random
import hashlib
import uuid
from datetime import datetime, timedelta
from decimal import Decimal
import string

# Configuration
OUTPUT_FILE = "ecommerce_full_database.sql"
NUM_USERS = 2000
NUM_PRODUCTS = 500
NUM_ORDERS = 5000
NUM_REVIEWS = 3000

# Sample data pools
FIRST_NAMES = ["James", "Mary", "John", "Patricia", "Robert", "Jennifer", "Michael", "Linda", 
               "William", "Elizabeth", "David", "Barbara", "Richard", "Susan", "Joseph", "Jessica",
               "Thomas", "Sarah", "Charles", "Karen", "Christopher", "Lisa", "Daniel", "Nancy",
               "Matthew", "Betty", "Anthony", "Margaret", "Mark", "Sandra", "Donald", "Ashley",
               "Steven", "Kimberly", "Paul", "Emily", "Andrew", "Donna", "Joshua", "Michelle"]

LAST_NAMES = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis",
              "Rodriguez", "Martinez", "Hernandez", "Lopez", "Gonzalez", "Wilson", "Anderson",
              "Thomas", "Taylor", "Moore", "Jackson", "Martin", "Lee", "Perez", "Thompson",
              "White", "Harris", "Sanchez", "Clark", "Ramirez", "Lewis", "Robinson", "Walker"]

CITIES = ["New York", "Los Angeles", "Chicago", "Houston", "Phoenix", "Philadelphia", "San Antonio",
          "San Diego", "Dallas", "San Jose", "Austin", "Jacksonville", "Fort Worth", "Columbus",
          "Charlotte", "Seattle", "Denver", "Boston", "Portland", "Las Vegas", "Miami", "Atlanta"]

STATES = ["NY", "CA", "IL", "TX", "AZ", "PA", "TX", "CA", "TX", "CA", "TX", "FL", "TX", "OH",
          "NC", "WA", "CO", "MA", "OR", "NV", "FL", "GA"]

STREET_TYPES = ["St", "Ave", "Blvd", "Dr", "Ln", "Rd", "Way", "Ct", "Pl"]

PRODUCT_ADJECTIVES = ["Premium", "Deluxe", "Professional", "Ultimate", "Essential", "Classic",
                      "Modern", "Vintage", "Luxury", "Elite", "Smart", "Ultra", "Pro", "Max"]

ELECTRONICS = ["Laptop", "Smartphone", "Tablet", "Headphones", "Speaker", "Monitor", "Keyboard",
               "Mouse", "Camera", "Smartwatch", "TV", "Gaming Console", "Drone", "VR Headset"]

CLOTHING = ["T-Shirt", "Jeans", "Jacket", "Dress", "Sweater", "Hoodie", "Pants", "Shorts",
            "Skirt", "Blouse", "Coat", "Sneakers", "Boots", "Sandals"]

HOME_ITEMS = ["Sofa", "Chair", "Table", "Lamp", "Rug", "Mirror", "Bookshelf", "Bed Frame",
              "Mattress", "Desk", "Cabinet", "Ottoman", "Clock", "Vase"]

SPORTS = ["Yoga Mat", "Dumbbells", "Resistance Bands", "Running Shoes", "Tennis Racket",
          "Basketball", "Football", "Soccer Ball", "Golf Clubs", "Bicycle", "Skateboard"]

def generate_email(first, last, domain_num):
    domains = ["gmail.com", "yahoo.com", "hotmail.com", "outlook.com", "icloud.com"]
    return f"{first.lower()}.{last.lower()}{domain_num}@{random.choice(domains)}"

def generate_phone():
    return f"+1{random.randint(200,999)}{random.randint(100,999)}{random.randint(1000,9999)}"

def generate_address():
    return f"{random.randint(100, 9999)} {random.choice(FIRST_NAMES)} {random.choice(STREET_TYPES)}"

def generate_password_hash(password):
    return hashlib.sha256(password.encode()).hexdigest()

def generate_sku(prefix, num):
    return f"{prefix}-{str(num).zfill(6)}"

def generate_slug(name):
    return name.lower().replace(" ", "-").replace("'", "")[:120]

def random_date(start_year=2023, end_year=2026):
    start = datetime(start_year, 1, 1)
    end = datetime(end_year, 1, 31)
    delta = end - start
    random_days = random.randint(0, delta.days)
    return start + timedelta(days=random_days)

def escape_sql(text):
    return text.replace("'", "''")

def main():
    sql_lines = []
    
    # Header
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- E-COMMERCE DATABASE - FULL DATA + VIEWS + FUNCTIONS + SPs")
    sql_lines.append(f"-- Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    sql_lines.append(f"-- Records: {NUM_USERS} users, {NUM_PRODUCTS} products, {NUM_ORDERS} orders")
    sql_lines.append("-- ============================================================")
    sql_lines.append("")
    
    # ========== USERS ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- USER DATA")
    sql_lines.append("-- ============================================================")
    sql_lines.append("INSERT INTO users (email, password_hash, first_name, last_name, phone, status, created_at) VALUES")
    
    user_values = []
    for i in range(1, NUM_USERS + 1):
        first = random.choice(FIRST_NAMES)
        last = random.choice(LAST_NAMES)
        email = generate_email(first, last, i)
        password = generate_password_hash("password123")
        phone = generate_phone()
        status = random.choices(["active", "inactive", "suspended"], weights=[90, 8, 2])[0]
        created = random_date(2023, 2025).strftime('%Y-%m-%d %H:%M:%S')
        user_values.append(f"('{email}', '{password}', '{first}', '{last}', '{phone}', '{status}', '{created}')")
    
    sql_lines.append(",\n".join(user_values) + ";")
    sql_lines.append("")
    
    # ========== USER ADDRESSES ==========
    sql_lines.append("-- USER ADDRESSES")
    sql_lines.append("INSERT INTO user_addresses (user_id, address_type, is_default, first_name, last_name, address_line1, city, state_province, postal_code, country_code) VALUES")
    
    addr_values = []
    for i in range(1, NUM_USERS + 1):
        first = random.choice(FIRST_NAMES)
        last = random.choice(LAST_NAMES)
        city_idx = random.randint(0, len(CITIES) - 1)
        addr = generate_address()
        postal = f"{random.randint(10000, 99999)}"
        addr_values.append(f"({i}, 'both', TRUE, '{first}', '{last}', '{addr}', '{CITIES[city_idx]}', '{STATES[city_idx]}', '{postal}', 'US')")
    
    sql_lines.append(",\n".join(addr_values) + ";")
    sql_lines.append("")
    
    # ========== PRODUCTS ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- PRODUCT DATA")
    sql_lines.append("-- ============================================================")
    sql_lines.append("INSERT INTO products (sku, name, slug, brand_id, short_description, base_price, sale_price, status, is_featured, created_at) VALUES")
    
    product_values = []
    all_products = ELECTRONICS + CLOTHING + HOME_ITEMS + SPORTS
    
    for i in range(1, NUM_PRODUCTS + 1):
        adj = random.choice(PRODUCT_ADJECTIVES)
        item = random.choice(all_products)
        name = f"{adj} {item}"
        sku = generate_sku("PRD", i)
        slug = generate_slug(name) + f"-{i}"
        brand_id = random.randint(1, 4)
        desc = f"High-quality {name.lower()} for everyday use"
        base_price = round(random.uniform(19.99, 999.99), 2)
        sale_price = round(base_price * random.uniform(0.7, 0.95), 2) if random.random() < 0.3 else "NULL"
        status = random.choices(["active", "draft", "inactive"], weights=[85, 10, 5])[0]
        featured = 1 if random.random() < 0.1 else 0
        created = random_date(2023, 2025).strftime('%Y-%m-%d %H:%M:%S')
        
        sale_val = f"{sale_price}" if sale_price != "NULL" else "NULL"
        product_values.append(f"('{sku}', '{escape_sql(name)}', '{slug}', {brand_id}, '{escape_sql(desc)}', {base_price}, {sale_val}, '{status}', {featured}, '{created}')")
    
    sql_lines.append(",\n".join(product_values) + ";")
    sql_lines.append("")
    
    # ========== PRODUCT CATEGORIES ==========
    sql_lines.append("-- PRODUCT CATEGORIES")
    sql_lines.append("INSERT INTO product_categories (product_id, category_id, is_primary) VALUES")
    prod_cat_values = []
    for i in range(1, NUM_PRODUCTS + 1):
        cat_id = random.randint(1, 5)
        prod_cat_values.append(f"({i}, {cat_id}, TRUE)")
    sql_lines.append(",\n".join(prod_cat_values) + ";")
    sql_lines.append("")
    
    # ========== PRODUCT VARIANTS ==========
    sql_lines.append("-- PRODUCT VARIANTS")
    sql_lines.append("INSERT INTO product_variants (product_id, sku, name, price, stock_quantity, is_active) VALUES")
    variant_values = []
    variant_id = 1
    for i in range(1, NUM_PRODUCTS + 1):
        num_variants = random.randint(1, 4)
        sizes = ["XS", "S", "M", "L", "XL"]
        for v in range(num_variants):
            sku = f"VAR-{str(variant_id).zfill(6)}"
            name = sizes[v] if v < len(sizes) else f"Variant {v+1}"
            price = round(random.uniform(19.99, 499.99), 2)
            stock = random.randint(0, 200)
            variant_values.append(f"({i}, '{sku}', '{name}', {price}, {stock}, TRUE)")
            variant_id += 1
    sql_lines.append(",\n".join(variant_values) + ";")
    sql_lines.append("")
    
    total_variants = variant_id - 1
    
    # ========== INVENTORY ==========
    sql_lines.append("-- INVENTORY")
    sql_lines.append("INSERT INTO inventory (variant_id, warehouse_id, quantity, reserved_quantity) VALUES")
    inv_values = []
    for i in range(1, min(total_variants + 1, 2001)):
        qty = random.randint(0, 500)
        reserved = random.randint(0, min(qty, 50))
        inv_values.append(f"({i}, 1, {qty}, {reserved})")
    sql_lines.append(",\n".join(inv_values) + ";")
    sql_lines.append("")
    
    # ========== ORDERS ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- ORDER DATA")
    sql_lines.append("-- ============================================================")
    sql_lines.append("INSERT INTO orders (order_number, user_id, status, payment_status, subtotal, shipping_total, tax_total, grand_total, items_count, billing_email, shipping_method, created_at) VALUES")
    
    order_values = []
    for i in range(1, NUM_ORDERS + 1):
        order_num = f"ORD-{str(i).zfill(8)}"
        user_id = random.randint(1, NUM_USERS)
        status = random.choices(["pending", "confirmed", "processing", "shipped", "delivered", "cancelled"], 
                               weights=[5, 10, 15, 20, 45, 5])[0]
        payment = random.choices(["pending", "paid", "failed"], weights=[10, 85, 5])[0]
        subtotal = round(random.uniform(29.99, 999.99), 2)
        shipping = round(random.uniform(0, 29.99), 2)
        tax = round(subtotal * 0.08, 2)
        total = round(subtotal + shipping + tax, 2)
        items = random.randint(1, 5)
        email = f"user{user_id}@example.com"
        ship_method = random.choice(["standard", "express", "overnight", "free"])
        created = random_date(2024, 2026).strftime('%Y-%m-%d %H:%M:%S')
        
        order_values.append(f"('{order_num}', {user_id}, '{status}', '{payment}', {subtotal}, {shipping}, {tax}, {total}, {items}, '{email}', '{ship_method}', '{created}')")
    
    sql_lines.append(",\n".join(order_values) + ";")
    sql_lines.append("")
    
    # ========== ORDER ITEMS ==========
    sql_lines.append("-- ORDER ITEMS")
    sql_lines.append("INSERT INTO order_items (order_id, product_id, variant_id, sku, name, quantity, unit_price, total) VALUES")
    order_item_values = []
    for i in range(1, NUM_ORDERS + 1):
        num_items = random.randint(1, 4)
        for _ in range(num_items):
            prod_id = random.randint(1, NUM_PRODUCTS)
            var_id = random.randint(1, min(total_variants, 1000))
            sku = f"ITM-{random.randint(100000, 999999)}"
            name = f"Product {prod_id}"
            qty = random.randint(1, 3)
            price = round(random.uniform(19.99, 299.99), 2)
            total = round(price * qty, 2)
            order_item_values.append(f"({i}, {prod_id}, {var_id}, '{sku}', '{name}', {qty}, {price}, {total})")
    sql_lines.append(",\n".join(order_item_values) + ";")
    sql_lines.append("")
    
    # ========== REVIEWS ==========
    sql_lines.append("-- PRODUCT REVIEWS")
    sql_lines.append("INSERT INTO product_reviews (product_id, user_id, rating, title, content, is_verified_purchase, is_approved, created_at) VALUES")
    review_titles = ["Great product!", "Highly recommend", "Good value", "Excellent quality", "Worth the price",
                     "Could be better", "Decent purchase", "Love it!", "Perfect!", "Amazing!"]
    review_contents = [
        "Exactly what I was looking for. Fast shipping too!",
        "The quality exceeded my expectations. Will buy again.",
        "Good product for the price. Shipping was quick.",
        "Very satisfied with my purchase. Recommended!",
        "Works as described. Happy with my purchase."
    ]
    review_values = []
    for i in range(1, NUM_REVIEWS + 1):
        prod_id = random.randint(1, NUM_PRODUCTS)
        user_id = random.randint(1, NUM_USERS)
        rating = random.choices([1, 2, 3, 4, 5], weights=[2, 5, 15, 35, 43])[0]
        title = escape_sql(random.choice(review_titles))
        content = escape_sql(random.choice(review_contents))
        verified = 1 if random.random() < 0.7 else 0
        approved = 1 if random.random() < 0.9 else 0
        created = random_date(2024, 2026).strftime('%Y-%m-%d %H:%M:%S')
        review_values.append(f"({prod_id}, {user_id}, {rating}, '{title}', '{content}', {verified}, {approved}, '{created}')")
    sql_lines.append(",\n".join(review_values) + ";")
    sql_lines.append("")
    
    # ========== PAYMENTS ==========
    sql_lines.append("-- PAYMENTS")
    sql_lines.append("INSERT INTO payments (order_id, payment_method_id, transaction_id, amount, currency_code, status, created_at) VALUES")
    payment_values = []
    for i in range(1, NUM_ORDERS + 1):
        method_id = random.randint(1, 4)
        trans_id = f"TXN-{uuid.uuid4().hex[:16].upper()}"
        amount = round(random.uniform(29.99, 999.99), 2)
        status = random.choices(["captured", "pending", "failed"], weights=[90, 7, 3])[0]
        created = random_date(2024, 2026).strftime('%Y-%m-%d %H:%M:%S')
        payment_values.append(f"({i}, {method_id}, '{trans_id}', {amount}, 'USD', '{status}', '{created}')")
    sql_lines.append(",\n".join(payment_values) + ";")
    sql_lines.append("")
    
    # ========== WISHLISTS ==========
    sql_lines.append("-- WISHLISTS")
    sql_lines.append("INSERT INTO wishlists (user_id, variant_id, notify_on_sale) VALUES")
    wishlist_values = []
    for _ in range(500):
        user_id = random.randint(1, NUM_USERS)
        var_id = random.randint(1, min(total_variants, 1000))
        notify = 1 if random.random() < 0.5 else 0
        wishlist_values.append(f"({user_id}, {var_id}, {notify})")
    sql_lines.append(",\n".join(wishlist_values) + ";")
    sql_lines.append("")
    
    # ========== VIEWS ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- VIEWS")
    sql_lines.append("-- ============================================================")
    sql_lines.append("")
    
    # View 1: Sales Summary
    sql_lines.append("""
-- View: Daily Sales Summary
CREATE OR REPLACE VIEW v_daily_sales AS
SELECT 
    DATE(o.created_at) AS sale_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.user_id) AS unique_customers,
    SUM(o.grand_total) AS total_revenue,
    AVG(o.grand_total) AS avg_order_value,
    SUM(o.items_count) AS total_items_sold
FROM orders o
WHERE o.payment_status = 'paid'
GROUP BY DATE(o.created_at)
ORDER BY sale_date DESC;
""")
    
    # View 2: Top Products
    sql_lines.append("""
-- View: Top Selling Products
CREATE OR REPLACE VIEW v_top_products AS
SELECT 
    p.product_id,
    p.name AS product_name,
    p.sku,
    b.name AS brand_name,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.total) AS total_revenue,
    AVG(pr.rating) AS avg_rating,
    COUNT(DISTINCT pr.review_id) AS review_count
FROM products p
LEFT JOIN brands b ON p.brand_id = b.brand_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN product_reviews pr ON p.product_id = pr.product_id
GROUP BY p.product_id, p.name, p.sku, b.name
ORDER BY total_revenue DESC;
""")
    
    # View 3: Customer Lifetime Value
    sql_lines.append("""
-- View: Customer Lifetime Value
CREATE OR REPLACE VIEW v_customer_ltv AS
SELECT 
    u.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS customer_name,
    u.email,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.grand_total) AS lifetime_value,
    AVG(o.grand_total) AS avg_order_value,
    MIN(o.created_at) AS first_order_date,
    MAX(o.created_at) AS last_order_date,
    DATEDIFF(MAX(o.created_at), MIN(o.created_at)) AS customer_days
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id AND o.payment_status = 'paid'
GROUP BY u.user_id, u.first_name, u.last_name, u.email
HAVING total_orders > 0
ORDER BY lifetime_value DESC;
""")
    
    # View 4: Low Stock Alert
    sql_lines.append("""
-- View: Low Stock Alert
CREATE OR REPLACE VIEW v_low_stock_alert AS
SELECT 
    p.product_id,
    p.name AS product_name,
    p.sku AS product_sku,
    pv.variant_id,
    pv.sku AS variant_sku,
    pv.name AS variant_name,
    i.quantity AS current_stock,
    i.reserved_quantity,
    (i.quantity - i.reserved_quantity) AS available_stock,
    i.reorder_point,
    CASE 
        WHEN i.quantity = 0 THEN 'OUT_OF_STOCK'
        WHEN i.quantity <= i.reorder_point THEN 'LOW_STOCK'
        ELSE 'OK'
    END AS stock_status
FROM products p
JOIN product_variants pv ON p.product_id = pv.product_id
JOIN inventory i ON pv.variant_id = i.variant_id
WHERE i.quantity <= i.reorder_point
ORDER BY i.quantity ASC;
""")
    
    # View 5: Monthly Revenue Report
    sql_lines.append("""
-- View: Monthly Revenue Report
CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT 
    YEAR(o.created_at) AS year,
    MONTH(o.created_at) AS month,
    DATE_FORMAT(o.created_at, '%Y-%m') AS period,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.subtotal) AS subtotal,
    SUM(o.shipping_total) AS shipping_revenue,
    SUM(o.tax_total) AS tax_collected,
    SUM(o.grand_total) AS gross_revenue,
    SUM(o.grand_total) - SUM(o.shipping_total) - SUM(o.tax_total) AS net_revenue
FROM orders o
WHERE o.payment_status = 'paid'
GROUP BY YEAR(o.created_at), MONTH(o.created_at), DATE_FORMAT(o.created_at, '%Y-%m')
ORDER BY year DESC, month DESC;
""")
    
    # ========== FUNCTIONS ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- FUNCTIONS")
    sql_lines.append("-- ============================================================")
    sql_lines.append("")
    
    sql_lines.append("""
-- Function: Calculate Order Total
DELIMITER //
CREATE FUNCTION fn_calculate_order_total(p_order_id BIGINT) 
RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2);
    SELECT COALESCE(SUM(total), 0) INTO v_total
    FROM order_items WHERE order_id = p_order_id;
    RETURN v_total;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- Function: Get Product Rating
DELIMITER //
CREATE FUNCTION fn_get_product_rating(p_product_id BIGINT) 
RETURNS DECIMAL(3,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_rating DECIMAL(3,2);
    SELECT COALESCE(AVG(rating), 0) INTO v_rating
    FROM product_reviews 
    WHERE product_id = p_product_id AND is_approved = TRUE;
    RETURN v_rating;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- Function: Check Stock Availability
DELIMITER //
CREATE FUNCTION fn_check_stock(p_variant_id BIGINT, p_quantity INT) 
RETURNS BOOLEAN
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_available INT;
    SELECT COALESCE(SUM(quantity - reserved_quantity), 0) INTO v_available
    FROM inventory WHERE variant_id = p_variant_id;
    RETURN v_available >= p_quantity;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- Function: Calculate Customer LTV
DELIMITER //
CREATE FUNCTION fn_customer_ltv(p_user_id BIGINT) 
RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_ltv DECIMAL(12,2);
    SELECT COALESCE(SUM(grand_total), 0) INTO v_ltv
    FROM orders 
    WHERE user_id = p_user_id AND payment_status = 'paid';
    RETURN v_ltv;
END //
DELIMITER ;
""")
    
    # ========== STORED PROCEDURES ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- STORED PROCEDURES")
    sql_lines.append("-- ============================================================")
    sql_lines.append("")
    
    sql_lines.append("""
-- SP: Create New Order
DELIMITER //
CREATE PROCEDURE sp_create_order(
    IN p_user_id BIGINT,
    IN p_shipping_method VARCHAR(100),
    OUT p_order_id BIGINT,
    OUT p_order_number VARCHAR(50)
)
BEGIN
    DECLARE v_order_num VARCHAR(50);
    SET v_order_num = CONCAT('ORD-', LPAD(FLOOR(RAND() * 100000000), 8, '0'));
    
    INSERT INTO orders (order_number, user_id, status, payment_status, 
                       subtotal, shipping_total, tax_total, grand_total, 
                       items_count, shipping_method, created_at)
    VALUES (v_order_num, p_user_id, 'pending', 'pending', 
            0, 0, 0, 0, 0, p_shipping_method, NOW());
    
    SET p_order_id = LAST_INSERT_ID();
    SET p_order_number = v_order_num;
    
    INSERT INTO order_history (order_id, status, comment, created_at)
    VALUES (p_order_id, 'pending', 'Order created', NOW());
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- SP: Add Item to Order
DELIMITER //
CREATE PROCEDURE sp_add_order_item(
    IN p_order_id BIGINT,
    IN p_variant_id BIGINT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_product_id BIGINT;
    DECLARE v_sku VARCHAR(100);
    DECLARE v_name VARCHAR(255);
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_total DECIMAL(12,2);
    
    SELECT pv.product_id, pv.sku, COALESCE(pv.name, p.name), 
           COALESCE(pv.price, p.base_price)
    INTO v_product_id, v_sku, v_name, v_price
    FROM product_variants pv
    JOIN products p ON pv.product_id = p.product_id
    WHERE pv.variant_id = p_variant_id;
    
    SET v_total = v_price * p_quantity;
    
    INSERT INTO order_items (order_id, product_id, variant_id, sku, name, 
                            quantity, unit_price, total)
    VALUES (p_order_id, v_product_id, p_variant_id, v_sku, v_name, 
            p_quantity, v_price, v_total);
    
    UPDATE orders SET 
        subtotal = subtotal + v_total,
        items_count = items_count + p_quantity,
        grand_total = subtotal + shipping_total + tax_total
    WHERE order_id = p_order_id;
    
    UPDATE inventory SET reserved_quantity = reserved_quantity + p_quantity
    WHERE variant_id = p_variant_id;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- SP: Process Payment
DELIMITER //
CREATE PROCEDURE sp_process_payment(
    IN p_order_id BIGINT,
    IN p_payment_method_id INT,
    IN p_transaction_id VARCHAR(255),
    OUT p_success BOOLEAN
)
BEGIN
    DECLARE v_amount DECIMAL(12,2);
    
    SELECT grand_total INTO v_amount FROM orders WHERE order_id = p_order_id;
    
    INSERT INTO payments (order_id, payment_method_id, transaction_id, 
                         amount, currency_code, status, created_at)
    VALUES (p_order_id, p_payment_method_id, p_transaction_id, 
            v_amount, 'USD', 'captured', NOW());
    
    UPDATE orders SET payment_status = 'paid', status = 'confirmed' 
    WHERE order_id = p_order_id;
    
    INSERT INTO order_history (order_id, status, comment, created_at)
    VALUES (p_order_id, 'confirmed', CONCAT('Payment received: ', p_transaction_id), NOW());
    
    SET p_success = TRUE;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- SP: Update Order Status
DELIMITER //
CREATE PROCEDURE sp_update_order_status(
    IN p_order_id BIGINT,
    IN p_new_status VARCHAR(50),
    IN p_comment TEXT
)
BEGIN
    UPDATE orders SET 
        status = p_new_status,
        updated_at = NOW(),
        shipped_at = CASE WHEN p_new_status = 'shipped' THEN NOW() ELSE shipped_at END,
        delivered_at = CASE WHEN p_new_status = 'delivered' THEN NOW() ELSE delivered_at END,
        cancelled_at = CASE WHEN p_new_status = 'cancelled' THEN NOW() ELSE cancelled_at END
    WHERE order_id = p_order_id;
    
    INSERT INTO order_history (order_id, status, comment, created_at)
    VALUES (p_order_id, p_new_status, p_comment, NOW());
    
    IF p_new_status = 'shipped' THEN
        UPDATE inventory i
        JOIN order_items oi ON i.variant_id = oi.variant_id
        SET i.quantity = i.quantity - oi.quantity,
            i.reserved_quantity = i.reserved_quantity - oi.quantity
        WHERE oi.order_id = p_order_id;
    END IF;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- SP: Generate Sales Report
DELIMITER //
CREATE PROCEDURE sp_sales_report(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT user_id) AS unique_customers,
        SUM(grand_total) AS total_revenue,
        AVG(grand_total) AS avg_order_value,
        SUM(items_count) AS total_items,
        SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled_orders
    FROM orders
    WHERE DATE(created_at) BETWEEN p_start_date AND p_end_date
      AND payment_status = 'paid';
    
    SELECT 
        DATE(created_at) AS sale_date,
        COUNT(*) AS orders,
        SUM(grand_total) AS revenue
    FROM orders
    WHERE DATE(created_at) BETWEEN p_start_date AND p_end_date
      AND payment_status = 'paid'
    GROUP BY DATE(created_at)
    ORDER BY sale_date;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- SP: Restock Inventory
DELIMITER //
CREATE PROCEDURE sp_restock_inventory(
    IN p_variant_id BIGINT,
    IN p_warehouse_id INT,
    IN p_quantity INT,
    IN p_notes TEXT
)
BEGIN
    UPDATE inventory SET 
        quantity = quantity + p_quantity,
        last_restocked_at = NOW()
    WHERE variant_id = p_variant_id AND warehouse_id = p_warehouse_id;
    
    IF ROW_COUNT() = 0 THEN
        INSERT INTO inventory (variant_id, warehouse_id, quantity, last_restocked_at)
        VALUES (p_variant_id, p_warehouse_id, p_quantity, NOW());
    END IF;
    
    INSERT INTO inventory_transactions (variant_id, warehouse_id, type, quantity, notes, created_at)
    VALUES (p_variant_id, p_warehouse_id, 'received', p_quantity, p_notes, NOW());
END //
DELIMITER ;
""")
    
    # ========== TRIGGERS ==========
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- TRIGGERS")
    sql_lines.append("-- ============================================================")
    sql_lines.append("")
    
    sql_lines.append("""
-- Trigger: Update product rating after review
DELIMITER //
CREATE TRIGGER tr_update_product_rating
AFTER INSERT ON product_reviews
FOR EACH ROW
BEGIN
    UPDATE products SET 
        rating_average = (SELECT AVG(rating) FROM product_reviews WHERE product_id = NEW.product_id AND is_approved = TRUE),
        rating_count = (SELECT COUNT(*) FROM product_reviews WHERE product_id = NEW.product_id AND is_approved = TRUE)
    WHERE product_id = NEW.product_id;
END //
DELIMITER ;
""")
    
    sql_lines.append("""
-- Trigger: Log inventory changes
DELIMITER //
CREATE TRIGGER tr_log_inventory_update
AFTER UPDATE ON inventory
FOR EACH ROW
BEGIN
    IF OLD.quantity != NEW.quantity THEN
        INSERT INTO inventory_transactions (variant_id, warehouse_id, type, quantity, notes, created_at)
        VALUES (NEW.variant_id, NEW.warehouse_id, 'adjusted', NEW.quantity - OLD.quantity, 'Automatic adjustment', NOW());
    END IF;
END //
DELIMITER ;
""")
    
    sql_lines.append("")
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- END OF SCRIPT")
    sql_lines.append(f"-- Total: {NUM_USERS} users, {NUM_PRODUCTS} products, {NUM_ORDERS} orders, {NUM_REVIEWS} reviews")
    sql_lines.append("-- ============================================================")
    
    # Write to file
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        f.write("\n".join(sql_lines))
    
    print(f"Generated {OUTPUT_FILE}")
    print(f"  - {NUM_USERS} users")
    print(f"  - {NUM_PRODUCTS} products")
    print(f"  - {total_variants} product variants")
    print(f"  - {NUM_ORDERS} orders")
    print(f"  - {NUM_REVIEWS} reviews")
    print(f"  - 5 Views")
    print(f"  - 4 Functions")
    print(f"  - 6 Stored Procedures")
    print(f"  - 2 Triggers")

if __name__ == "__main__":
    main()
