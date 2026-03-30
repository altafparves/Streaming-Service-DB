-- ==========================================
-- FINAL STREAMING RELATIONAL SCHEMA (DDL)
-- Maps Sakila's concepts into a stream platform
-- ==========================================

-- 1. Metadata Tables (Formerly from Sakila film dependencies)
CREATE TABLE language (
    language_id SERIAL PRIMARY KEY,
    name CHAR(20) NOT NULL,
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    name VARCHAR(25) NOT NULL
);

-- 2. Core Content Table (Replaces Sakila 'film')
CREATE TABLE content (
    content_id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    release_year INT,
    language_id INT REFERENCES language(language_id),
    length SMALLINT,
    rating VARCHAR(10),
    type VARCHAR(20) CHECK (type IN ('MOVIE', 'SERIES')),
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Join table for Content to Genres (Replaces film_category)
CREATE TABLE content_genres (
    content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
    genre_id INT REFERENCES genres(genre_id) ON DELETE CASCADE,
    PRIMARY KEY (content_id, genre_id)
);

-- 3. Geography & Location Tables (Retained from Sakila for regional metrics)
CREATE TABLE country (
    country_id SERIAL PRIMARY KEY,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE city (
    city_id SERIAL PRIMARY KEY,
    city VARCHAR(50) NOT NULL,
    country_id INT REFERENCES country(country_id)
);

CREATE TABLE address (
    address_id SERIAL PRIMARY KEY,
    address VARCHAR(50) NOT NULL,
    city_id INT REFERENCES city(city_id),
    postal_code VARCHAR(10)
);

-- 4. User Account Table (Replaces Sakila 'customer')
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL,
    email VARCHAR(50) UNIQUE NOT NULL,
    address_id INT REFERENCES address(address_id),
    subscription_status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (subscription_status IN ('ACTIVE', 'CANCELLED', 'PAUSED')),
    hashed_password TEXT NOT NULL,
    create_date DATE DEFAULT CURRENT_DATE
);

-- 5. Streaming Events (Replaces Sakila 'rental')
CREATE TABLE streaming_sessions (
    session_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    content_id INT REFERENCES content(content_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    device VARCHAR(50),
    avg_bitrate_kbps INT,
    buffering_events INT
);

-- 6. User Watch History (New Feature)
CREATE TABLE watch_history (
    history_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    content_id INT REFERENCES content(content_id),
    watched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    progress FLOAT CHECK (progress >= 0.0 AND progress <= 100.0)
);

-- 7. Recommendation Matrix (New Feature - Co-Watching)
CREATE TABLE recommendation_metrics (
    content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
    related_content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
    co_watch_count INT DEFAULT 0,
    PRIMARY KEY (content_id, related_content_id)
);

-- 8. Licensing and Regional Availability (New Feature)
CREATE TABLE licenses (
    license_id SERIAL PRIMARY KEY,
    provider_name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL,
    start_date DATE,
    end_date DATE
);

CREATE TABLE content_availability (
    content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
    region VARCHAR(50) NOT NULL,
    license_id INT REFERENCES licenses(license_id) ON DELETE CASCADE,
    start_date DATE,
    end_date DATE,
    PRIMARY KEY (content_id, region)
);

-- ==========================================
-- INDEXES FOR ANALYTIC WORKLOADS
-- ==========================================
CREATE INDEX idx_streaming_start ON streaming_sessions(start_time);
CREATE INDEX idx_users_status ON users(subscription_status);
CREATE INDEX idx_users_createdate ON users(create_date);
CREATE INDEX idx_content_type ON content(type);
CREATE INDEX idx_watch_history_user ON watch_history(user_id);
CREATE INDEX idx_address_city ON address(city_id);
