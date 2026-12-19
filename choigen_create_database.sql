-- =========================================================
-- DATABASE: CHOIGEN
-- Description: Database for product comparison application
-- MySQL 8.0+
-- =========================================================

CREATE DATABASE IF NOT EXISTS choigen_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE choigen_db;

-- =========================================================
-- 1. USERS
-- =========================================================
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_full_name (full_name)
) ENGINE = InnoDB;

-- =========================================================
-- 2. BRANDS
-- =========================================================
CREATE TABLE IF NOT EXISTS brands (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    shopee_url VARCHAR(1000),
    is_advertiser BOOLEAN NOT NULL DEFAULT FALSE,
    status BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB;

-- =========================================================
-- 3. PRODUCTS
-- Specifications are stored separately in product_specs as JSON.
-- =========================================================
CREATE TABLE IF NOT EXISTS products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_group VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    brand_id BIGINT,
    description TEXT,
    price DECIMAL(15,2),
    sales_count INT UNSIGNED NOT NULL DEFAULT 0,
    image_url VARCHAR(500),
    product_url VARCHAR(1000),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_products_brand
        FOREIGN KEY (brand_id)
        REFERENCES brands(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    CONSTRAINT chk_products_price
        CHECK (price IS NULL OR price >= 0),

    INDEX idx_product_group (product_group),
    INDEX idx_product_brand (brand_id),
    INDEX idx_product_name (name)
) ENGINE = InnoDB;

-- =========================================================
-- 4. PRODUCT_SPECS
-- One product has at most one JSON specification document.
-- =========================================================
CREATE TABLE IF NOT EXISTS product_specs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL UNIQUE,
    specifications JSON NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_product_specs_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB;

-- =========================================================
-- 5. BRAND_ADS
-- =========================================================
CREATE TABLE IF NOT EXISTS brand_ads (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    brand_id BIGINT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    placement ENUM(
        'CatalogPage',
        'ProductDetailPage'
    ) NOT NULL,
    display_order INT NOT NULL DEFAULT 0,
    status BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_brand_ads_brand
        FOREIGN KEY (brand_id)
        REFERENCES brands(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    INDEX idx_brand_ads_brand (brand_id),
    INDEX idx_brand_ads_placement (placement),
    INDEX idx_brand_ads_status (status)
) ENGINE = InnoDB;

-- =========================================================
-- 6. PRODUCT_RATINGS
-- One aggregate rating record per product.
-- =========================================================
CREATE TABLE IF NOT EXISTS product_ratings (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL UNIQUE,
    average_rating DECIMAL(3,2) NOT NULL DEFAULT 0.00,
    total_reviews INT UNSIGNED NOT NULL DEFAULT 0,
    five_star INT UNSIGNED NOT NULL DEFAULT 0,
    four_star INT UNSIGNED NOT NULL DEFAULT 0,
    three_star INT UNSIGNED NOT NULL DEFAULT 0,
    two_star INT UNSIGNED NOT NULL DEFAULT 0,
    one_star INT UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_product_ratings_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT chk_average_rating
        CHECK (average_rating BETWEEN 0 AND 5),

    CONSTRAINT chk_total_reviews
        CHECK (
            total_reviews =
            five_star + four_star + three_star + two_star + one_star
        )
) ENGINE = InnoDB;

-- =========================================================
-- 7. COMPARISON_HISTORY
-- =========================================================
CREATE TABLE IF NOT EXISTS comparison_history (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    product_rank_1 BIGINT NOT NULL,
    product_rank_2 BIGINT,
    product_rank_3 BIGINT,
    product_rank_4 BIGINT,
    recommendation TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_comparison_history_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_comparison_history_product_1
        FOREIGN KEY (product_rank_1)
        REFERENCES products(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_comparison_history_product_2
        FOREIGN KEY (product_rank_2)
        REFERENCES products(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_comparison_history_product_3
        FOREIGN KEY (product_rank_3)
        REFERENCES products(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_comparison_history_product_4
        FOREIGN KEY (product_rank_4)
        REFERENCES products(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_comparison_history_user (user_id),
    INDEX idx_comparison_history_created_at (created_at)
) ENGINE = InnoDB;
