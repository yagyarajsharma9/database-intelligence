-- ============================================================
-- E-COMMERCE DATABASE SCHEMA
-- Production-Grade Design with 30+ Tables
-- Generated: 2026-02-03
-- Database: PostgreSQL / MySQL Compatible
-- ============================================================

-- ============================================================
-- SECTION 1: USER MANAGEMENT (5 Tables)
-- ============================================================

-- 1. Users - Core user accounts
CREATE TABLE users (
    user_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    avatar_url VARCHAR(500),
    email_verified BOOLEAN DEFAULT FALSE,
    phone_verified BOOLEAN DEFAULT FALSE,
    status ENUM('active', 'inactive', 'suspended', 'deleted') DEFAULT 'active',
    last_login_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_email (email),
    INDEX idx_users_status (status)
);

-- 2. User Addresses - Multiple addresses per user
CREATE TABLE user_addresses (
    address_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    address_type ENUM('billing', 'shipping', 'both') DEFAULT 'both',
    is_default BOOLEAN DEFAULT FALSE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    company VARCHAR(200),
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state_province VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country_code CHAR(2) NOT NULL,
    phone VARCHAR(20),
    delivery_instructions TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_addresses_user (user_id),
    INDEX idx_addresses_default (user_id, is_default)
);

-- 3. User Sessions - Authentication sessions
CREATE TABLE user_sessions (
    session_id VARCHAR(128) PRIMARY KEY,
    user_id BIGINT NOT NULL,
    device_fingerprint VARCHAR(255),
    ip_address VARCHAR(45),
    user_agent TEXT,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_sessions_user (user_id),
    INDEX idx_sessions_expires (expires_at)
);

-- 4. User Roles - Role-based access control
CREATE TABLE user_roles (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    permissions JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. User Role Assignments
CREATE TABLE user_role_assignments (
    user_id BIGINT NOT NULL,
    role_id INT NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_by BIGINT,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES user_roles(role_id) ON DELETE CASCADE
);

-- ============================================================
-- SECTION 2: PRODUCT CATALOG (8 Tables)
-- ============================================================

-- 6. Categories - Hierarchical product categories
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    parent_category_id INT NULL,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    image_url VARCHAR(500),
    meta_title VARCHAR(200),
    meta_description VARCHAR(500),
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    INDEX idx_categories_parent (parent_category_id),
    INDEX idx_categories_slug (slug),
    INDEX idx_categories_active (is_active)
);

-- 7. Brands
CREATE TABLE brands (
    brand_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(120) NOT NULL UNIQUE,
    logo_url VARCHAR(500),
    website_url VARCHAR(500),
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_brands_slug (slug)
);

-- 8. Products - Main product table
CREATE TABLE products (
    product_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    sku VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(280) NOT NULL UNIQUE,
    brand_id INT,
    short_description VARCHAR(500),
    full_description TEXT,
    base_price DECIMAL(12, 2) NOT NULL,
    sale_price DECIMAL(12, 2),
    cost_price DECIMAL(12, 2),
    currency_code CHAR(3) DEFAULT 'USD',
    tax_class_id INT,
    weight DECIMAL(10, 3),
    weight_unit ENUM('kg', 'lb', 'oz', 'g') DEFAULT 'kg',
    length DECIMAL(10, 2),
    width DECIMAL(10, 2),
    height DECIMAL(10, 2),
    dimension_unit ENUM('cm', 'in', 'm') DEFAULT 'cm',
    meta_title VARCHAR(200),
    meta_description VARCHAR(500),
    meta_keywords VARCHAR(500),
    status ENUM('draft', 'active', 'inactive', 'discontinued') DEFAULT 'draft',
    is_featured BOOLEAN DEFAULT FALSE,
    is_digital BOOLEAN DEFAULT FALSE,
    requires_shipping BOOLEAN DEFAULT TRUE,
    stock_management BOOLEAN DEFAULT TRUE,
    allow_backorders BOOLEAN DEFAULT FALSE,
    low_stock_threshold INT DEFAULT 5,
    sold_count INT DEFAULT 0,
    view_count BIGINT DEFAULT 0,
    rating_average DECIMAL(3, 2) DEFAULT 0.00,
    rating_count INT DEFAULT 0,
    published_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE SET NULL,
    INDEX idx_products_sku (sku),
    INDEX idx_products_slug (slug),
    INDEX idx_products_brand (brand_id),
    INDEX idx_products_status (status),
    INDEX idx_products_featured (is_featured),
    INDEX idx_products_price (base_price),
    FULLTEXT INDEX idx_products_search (name, short_description)
);

-- 9. Product Categories (Many-to-Many)
CREATE TABLE product_categories (
    product_id BIGINT NOT NULL,
    category_id INT NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (product_id, category_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE,
    INDEX idx_product_categories_cat (category_id)
);

-- 10. Product Attributes (Color, Size, Material, etc.)
CREATE TABLE product_attributes (
    attribute_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(120) NOT NULL UNIQUE,
    type ENUM('select', 'color', 'text', 'number', 'boolean') DEFAULT 'select',
    is_filterable BOOLEAN DEFAULT TRUE,
    is_visible BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 11. Product Attribute Values
CREATE TABLE product_attribute_values (
    value_id INT PRIMARY KEY AUTO_INCREMENT,
    attribute_id INT NOT NULL,
    value VARCHAR(255) NOT NULL,
    color_hex VARCHAR(7),
    sort_order INT DEFAULT 0,
    FOREIGN KEY (attribute_id) REFERENCES product_attributes(attribute_id) ON DELETE CASCADE,
    INDEX idx_attr_values_attr (attribute_id)
);

-- 12. Product Variants (SKU variations)
CREATE TABLE product_variants (
    variant_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    sku VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(255),
    price DECIMAL(12, 2),
    sale_price DECIMAL(12, 2),
    cost_price DECIMAL(12, 2),
    weight DECIMAL(10, 3),
    barcode VARCHAR(100),
    stock_quantity INT DEFAULT 0,
    reserved_quantity INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    image_url VARCHAR(500),
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    INDEX idx_variants_product (product_id),
    INDEX idx_variants_sku (sku),
    INDEX idx_variants_stock (stock_quantity)
);

-- 13. Product Variant Attributes
CREATE TABLE product_variant_attributes (
    variant_id BIGINT NOT NULL,
    attribute_id INT NOT NULL,
    value_id INT NOT NULL,
    PRIMARY KEY (variant_id, attribute_id),
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    FOREIGN KEY (attribute_id) REFERENCES product_attributes(attribute_id) ON DELETE CASCADE,
    FOREIGN KEY (value_id) REFERENCES product_attribute_values(value_id) ON DELETE CASCADE
);

-- ============================================================
-- SECTION 3: MEDIA & CONTENT (2 Tables)
-- ============================================================

-- 14. Product Images
CREATE TABLE product_images (
    image_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    variant_id BIGINT,
    url VARCHAR(500) NOT NULL,
    thumbnail_url VARCHAR(500),
    alt_text VARCHAR(255),
    is_primary BOOLEAN DEFAULT FALSE,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE SET NULL,
    INDEX idx_images_product (product_id),
    INDEX idx_images_primary (product_id, is_primary)
);

-- 15. Product Reviews
CREATE TABLE product_reviews (
    review_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    order_id BIGINT,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(200),
    content TEXT,
    pros TEXT,
    cons TEXT,
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    is_approved BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    unhelpful_count INT DEFAULT 0,
    admin_response TEXT,
    admin_responded_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_reviews_product (product_id),
    INDEX idx_reviews_user (user_id),
    INDEX idx_reviews_rating (product_id, rating),
    INDEX idx_reviews_approved (is_approved)
);

-- ============================================================
-- SECTION 4: INVENTORY MANAGEMENT (3 Tables)
-- ============================================================

-- 16. Warehouses
CREATE TABLE warehouses (
    warehouse_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(20) NOT NULL UNIQUE,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state_province VARCHAR(100),
    postal_code VARCHAR(20) NOT NULL,
    country_code CHAR(2) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    priority INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 17. Inventory
CREATE TABLE inventory (
    inventory_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    variant_id BIGINT NOT NULL,
    warehouse_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    reserved_quantity INT DEFAULT 0,
    reorder_point INT DEFAULT 10,
    reorder_quantity INT DEFAULT 50,
    last_restocked_at TIMESTAMP NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_inventory (variant_id, warehouse_id),
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE,
    INDEX idx_inventory_variant (variant_id),
    INDEX idx_inventory_warehouse (warehouse_id),
    INDEX idx_inventory_low_stock (quantity, reorder_point)
);

-- 18. Inventory Transactions (Stock movements)
CREATE TABLE inventory_transactions (
    transaction_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    variant_id BIGINT NOT NULL,
    warehouse_id INT NOT NULL,
    type ENUM('received', 'sold', 'returned', 'adjusted', 'transferred', 'reserved', 'unreserved') NOT NULL,
    quantity INT NOT NULL,
    reference_type VARCHAR(50),
    reference_id BIGINT,
    notes TEXT,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE,
    INDEX idx_inv_trans_variant (variant_id),
    INDEX idx_inv_trans_type (type),
    INDEX idx_inv_trans_date (created_at)
);

-- ============================================================
-- SECTION 5: ORDERS & CHECKOUT (5 Tables)
-- ============================================================

-- 19. Shopping Carts
CREATE TABLE shopping_carts (
    cart_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT,
    session_id VARCHAR(128),
    currency_code CHAR(3) DEFAULT 'USD',
    coupon_code VARCHAR(50),
    notes TEXT,
    expires_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_carts_user (user_id),
    INDEX idx_carts_session (session_id),
    INDEX idx_carts_expires (expires_at)
);

-- 20. Cart Items
CREATE TABLE cart_items (
    cart_item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    cart_id BIGINT NOT NULL,
    variant_id BIGINT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(12, 2) NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cart_id) REFERENCES shopping_carts(cart_id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    UNIQUE KEY uk_cart_variant (cart_id, variant_id),
    INDEX idx_cart_items_cart (cart_id)
);

-- 21. Orders
CREATE TABLE orders (
    order_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR(50) NOT NULL UNIQUE,
    user_id BIGINT,
    status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded', 'on_hold') DEFAULT 'pending',
    payment_status ENUM('pending', 'authorized', 'paid', 'partially_refunded', 'refunded', 'failed') DEFAULT 'pending',
    fulfillment_status ENUM('unfulfilled', 'partially_fulfilled', 'fulfilled', 'returned') DEFAULT 'unfulfilled',
    currency_code CHAR(3) DEFAULT 'USD',
    subtotal DECIMAL(12, 2) NOT NULL,
    discount_total DECIMAL(12, 2) DEFAULT 0.00,
    shipping_total DECIMAL(12, 2) DEFAULT 0.00,
    tax_total DECIMAL(12, 2) DEFAULT 0.00,
    grand_total DECIMAL(12, 2) NOT NULL,
    items_count INT DEFAULT 0,
    weight_total DECIMAL(10, 3) DEFAULT 0.000,
    coupon_code VARCHAR(50),
    coupon_discount DECIMAL(12, 2) DEFAULT 0.00,
    billing_first_name VARCHAR(100),
    billing_last_name VARCHAR(100),
    billing_company VARCHAR(200),
    billing_address1 VARCHAR(255),
    billing_address2 VARCHAR(255),
    billing_city VARCHAR(100),
    billing_state VARCHAR(100),
    billing_postal_code VARCHAR(20),
    billing_country CHAR(2),
    billing_phone VARCHAR(20),
    billing_email VARCHAR(255),
    shipping_first_name VARCHAR(100),
    shipping_last_name VARCHAR(100),
    shipping_company VARCHAR(200),
    shipping_address1 VARCHAR(255),
    shipping_address2 VARCHAR(255),
    shipping_city VARCHAR(100),
    shipping_state VARCHAR(100),
    shipping_postal_code VARCHAR(20),
    shipping_country CHAR(2),
    shipping_phone VARCHAR(20),
    shipping_method VARCHAR(100),
    shipping_carrier VARCHAR(50),
    tracking_number VARCHAR(100),
    customer_notes TEXT,
    admin_notes TEXT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    confirmed_at TIMESTAMP NULL,
    shipped_at TIMESTAMP NULL,
    delivered_at TIMESTAMP NULL,
    cancelled_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_orders_number (order_number),
    INDEX idx_orders_user (user_id),
    INDEX idx_orders_status (status),
    INDEX idx_orders_payment (payment_status),
    INDEX idx_orders_date (created_at),
    INDEX idx_orders_email (billing_email)
);

-- 22. Order Items
CREATE TABLE order_items (
    order_item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    variant_id BIGINT NOT NULL,
    sku VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    variant_name VARCHAR(255),
    quantity INT NOT NULL,
    unit_price DECIMAL(12, 2) NOT NULL,
    discount_amount DECIMAL(12, 2) DEFAULT 0.00,
    tax_amount DECIMAL(12, 2) DEFAULT 0.00,
    total DECIMAL(12, 2) NOT NULL,
    weight DECIMAL(10, 3),
    is_digital BOOLEAN DEFAULT FALSE,
    fulfilled_quantity INT DEFAULT 0,
    refunded_quantity INT DEFAULT 0,
    notes TEXT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    INDEX idx_order_items_order (order_id),
    INDEX idx_order_items_product (product_id),
    INDEX idx_order_items_variant (variant_id)
);

-- 23. Order History / Timeline
CREATE TABLE order_history (
    history_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL,
    comment TEXT,
    is_customer_notified BOOLEAN DEFAULT FALSE,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    INDEX idx_order_history_order (order_id),
    INDEX idx_order_history_date (created_at)
);

-- ============================================================
-- SECTION 6: PAYMENTS (2 Tables)
-- ============================================================

-- 24. Payment Methods
CREATE TABLE payment_methods (
    payment_method_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) NOT NULL UNIQUE,
    provider VARCHAR(50),
    description TEXT,
    instructions TEXT,
    icon_url VARCHAR(500),
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0,
    config JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 25. Payments
CREATE TABLE payments (
    payment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    payment_method_id INT NOT NULL,
    transaction_id VARCHAR(255),
    gateway_reference VARCHAR(255),
    amount DECIMAL(12, 2) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    status ENUM('pending', 'authorized', 'captured', 'partially_refunded', 'refunded', 'failed', 'cancelled') DEFAULT 'pending',
    error_code VARCHAR(50),
    error_message TEXT,
    card_brand VARCHAR(20),
    card_last_four CHAR(4),
    card_exp_month TINYINT,
    card_exp_year SMALLINT,
    billing_email VARCHAR(255),
    gateway_response JSON,
    refunded_amount DECIMAL(12, 2) DEFAULT 0.00,
    captured_at TIMESTAMP NULL,
    refunded_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id),
    INDEX idx_payments_order (order_id),
    INDEX idx_payments_transaction (transaction_id),
    INDEX idx_payments_status (status)
);

-- ============================================================
-- SECTION 7: PROMOTIONS & PRICING (3 Tables)
-- ============================================================

-- 26. Coupons
CREATE TABLE coupons (
    coupon_id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    type ENUM('percentage', 'fixed_amount', 'free_shipping', 'buy_x_get_y') NOT NULL,
    value DECIMAL(12, 2) NOT NULL,
    minimum_order_amount DECIMAL(12, 2),
    maximum_discount_amount DECIMAL(12, 2),
    usage_limit INT,
    usage_limit_per_user INT DEFAULT 1,
    used_count INT DEFAULT 0,
    applies_to ENUM('all', 'products', 'categories', 'brands') DEFAULT 'all',
    product_ids JSON,
    category_ids JSON,
    brand_ids JSON,
    exclude_sale_items BOOLEAN DEFAULT FALSE,
    start_date TIMESTAMP NULL,
    end_date TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_coupons_code (code),
    INDEX idx_coupons_dates (start_date, end_date),
    INDEX idx_coupons_active (is_active)
);

-- 27. Coupon Usage
CREATE TABLE coupon_usage (
    usage_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    coupon_id INT NOT NULL,
    user_id BIGINT,
    order_id BIGINT NOT NULL,
    discount_amount DECIMAL(12, 2) NOT NULL,
    used_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    INDEX idx_coupon_usage_coupon (coupon_id),
    INDEX idx_coupon_usage_user (user_id)
);

-- 28. Tax Classes
CREATE TABLE tax_classes (
    tax_class_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- SECTION 8: SHIPPING (2 Tables)
-- ============================================================

-- 29. Shipping Methods
CREATE TABLE shipping_methods (
    shipping_method_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) NOT NULL UNIQUE,
    carrier VARCHAR(50),
    description TEXT,
    calculation_type ENUM('flat_rate', 'weight_based', 'price_based', 'item_based', 'free') DEFAULT 'flat_rate',
    base_cost DECIMAL(10, 2) DEFAULT 0.00,
    per_item_cost DECIMAL(10, 2) DEFAULT 0.00,
    per_weight_cost DECIMAL(10, 2) DEFAULT 0.00,
    weight_unit ENUM('kg', 'lb') DEFAULT 'kg',
    free_shipping_threshold DECIMAL(12, 2),
    estimated_days_min INT,
    estimated_days_max INT,
    countries JSON,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 30. Shipping Zones
CREATE TABLE shipping_zones (
    zone_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    countries JSON NOT NULL,
    regions JSON,
    postcodes JSON,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- SECTION 9: WISHLIST & NOTIFICATIONS (2 Tables)
-- ============================================================

-- 31. Wishlists
CREATE TABLE wishlists (
    wishlist_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    variant_id BIGINT NOT NULL,
    notes TEXT,
    notify_on_sale BOOLEAN DEFAULT FALSE,
    notify_on_stock BOOLEAN DEFAULT FALSE,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_wishlist (user_id, variant_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    INDEX idx_wishlists_user (user_id)
);

-- 32. Email Subscriptions (Newsletter, alerts, etc.)
CREATE TABLE email_subscriptions (
    subscription_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    user_id BIGINT,
    type ENUM('newsletter', 'promotions', 'product_updates', 'order_updates') DEFAULT 'newsletter',
    is_subscribed BOOLEAN DEFAULT TRUE,
    subscribed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    unsubscribed_at TIMESTAMP NULL,
    UNIQUE KEY uk_email_type (email, type),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_subscriptions_email (email)
);

-- ============================================================
-- SECTION 10: ANALYTICS & LOGS (2 Tables)
-- ============================================================

-- 33. Product Views (Analytics)
CREATE TABLE product_views (
    view_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    user_id BIGINT,
    session_id VARCHAR(128),
    ip_address VARCHAR(45),
    user_agent TEXT,
    referrer VARCHAR(500),
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_views_product (product_id),
    INDEX idx_views_user (user_id),
    INDEX idx_views_date (viewed_at)
);

-- 34. Search Logs
CREATE TABLE search_logs (
    search_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    query VARCHAR(255) NOT NULL,
    user_id BIGINT,
    session_id VARCHAR(128),
    results_count INT DEFAULT 0,
    clicked_product_id BIGINT,
    filters_used JSON,
    searched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_search_query (query),
    INDEX idx_search_date (searched_at)
);

-- ============================================================
-- INSERT DEFAULT DATA
-- ============================================================

-- Default Roles
INSERT INTO user_roles (role_name, description, permissions) VALUES
('admin', 'Full system access', '{"all": true}'),
('manager', 'Store management access', '{"orders": true, "products": true, "customers": true}'),
('customer', 'Regular customer', '{"orders.own": true, "profile": true}');

-- Default Tax Class
INSERT INTO tax_classes (name, description, is_default) VALUES
('Standard', 'Standard tax rate', TRUE),
('Reduced', 'Reduced tax rate', FALSE),
('Zero', 'Zero tax rate', FALSE);

-- Default Payment Methods
INSERT INTO payment_methods (name, code, provider, is_active, sort_order) VALUES
('Credit Card', 'credit_card', 'stripe', TRUE, 1),
('PayPal', 'paypal', 'paypal', TRUE, 2),
('Bank Transfer', 'bank_transfer', NULL, TRUE, 3),
('Cash on Delivery', 'cod', NULL, TRUE, 4);

-- Default Shipping Methods
INSERT INTO shipping_methods (name, code, carrier, calculation_type, base_cost, estimated_days_min, estimated_days_max, is_active) VALUES
('Standard Shipping', 'standard', 'USPS', 'flat_rate', 5.99, 5, 7, TRUE),
('Express Shipping', 'express', 'FedEx', 'flat_rate', 14.99, 2, 3, TRUE),
('Overnight', 'overnight', 'UPS', 'flat_rate', 29.99, 1, 1, TRUE),
('Free Shipping', 'free', NULL, 'free', 0.00, 7, 10, TRUE);

-- Default Warehouse
INSERT INTO warehouses (name, code, address_line1, city, state_province, postal_code, country_code, is_active, priority) VALUES
('Main Warehouse', 'MAIN', '123 Commerce Street', 'Los Angeles', 'CA', '90001', 'US', TRUE, 1);

-- Sample Categories
INSERT INTO categories (name, slug, description, is_active, sort_order) VALUES
('Electronics', 'electronics', 'Electronic devices and accessories', TRUE, 1),
('Clothing', 'clothing', 'Apparel and fashion', TRUE, 2),
('Home & Garden', 'home-garden', 'Home improvement and garden supplies', TRUE, 3),
('Sports & Outdoors', 'sports-outdoors', 'Sporting goods and outdoor equipment', TRUE, 4),
('Books', 'books', 'Books, magazines, and publications', TRUE, 5);

-- Sample Brands
INSERT INTO brands (name, slug, is_active) VALUES
('TechPro', 'techpro', TRUE),
('FashionPlus', 'fashionplus', TRUE),
('HomeStyle', 'homestyle', TRUE),
('SportMax', 'sportmax', TRUE);

-- Sample Product Attributes
INSERT INTO product_attributes (name, slug, type, is_filterable) VALUES
('Color', 'color', 'color', TRUE),
('Size', 'size', 'select', TRUE),
('Material', 'material', 'select', TRUE),
('Brand', 'brand', 'select', TRUE);

-- Sample Attribute Values
INSERT INTO product_attribute_values (attribute_id, value, color_hex, sort_order) VALUES
(1, 'Black', '#000000', 1),
(1, 'White', '#FFFFFF', 2),
(1, 'Red', '#FF0000', 3),
(1, 'Blue', '#0000FF', 4),
(1, 'Green', '#00FF00', 5),
(2, 'XS', NULL, 1),
(2, 'S', NULL, 2),
(2, 'M', NULL, 3),
(2, 'L', NULL, 4),
(2, 'XL', NULL, 5),
(2, 'XXL', NULL, 6),
(3, 'Cotton', NULL, 1),
(3, 'Polyester', NULL, 2),
(3, 'Leather', NULL, 3),
(3, 'Metal', NULL, 4),
(3, 'Plastic', NULL, 5);

-- ============================================================
-- VIEWS FOR COMMON QUERIES
-- ============================================================

-- View: Product Inventory Summary
CREATE VIEW v_product_inventory AS
SELECT 
    p.product_id,
    p.name AS product_name,
    p.sku,
    pv.variant_id,
    pv.sku AS variant_sku,
    pv.name AS variant_name,
    SUM(i.quantity) AS total_quantity,
    SUM(i.reserved_quantity) AS total_reserved,
    SUM(i.quantity - i.reserved_quantity) AS available_quantity
FROM products p
JOIN product_variants pv ON p.product_id = pv.product_id
LEFT JOIN inventory i ON pv.variant_id = i.variant_id
GROUP BY p.product_id, p.name, p.sku, pv.variant_id, pv.sku, pv.name;

-- View: Order Summary
CREATE VIEW v_order_summary AS
SELECT 
    o.order_id,
    o.order_number,
    o.status,
    o.payment_status,
    o.fulfillment_status,
    o.grand_total,
    o.items_count,
    CONCAT(o.billing_first_name, ' ', o.billing_last_name) AS customer_name,
    o.billing_email,
    o.created_at
FROM orders o
ORDER BY o.created_at DESC;

-- View: Low Stock Products
CREATE VIEW v_low_stock_products AS
SELECT 
    p.product_id,
    p.name AS product_name,
    p.sku,
    pv.variant_id,
    pv.sku AS variant_sku,
    i.quantity,
    i.reorder_point,
    w.name AS warehouse_name
FROM products p
JOIN product_variants pv ON p.product_id = pv.product_id
JOIN inventory i ON pv.variant_id = i.variant_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
WHERE i.quantity <= i.reorder_point
ORDER BY i.quantity ASC;

-- ============================================================
-- END OF SCHEMA
-- ============================================================
