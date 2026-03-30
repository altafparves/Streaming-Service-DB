-- ==============================================================================
-- 1. DROP DEPENDENT VIEWS & FUNCTIONS
-- ==============================================================================
DROP VIEW IF EXISTS sales_by_store CASCADE;
DROP VIEW IF EXISTS sales_by_film_category CASCADE;
DROP VIEW IF EXISTS nicer_but_slower_film_list CASCADE;
DROP VIEW IF EXISTS film_list CASCADE;
DROP VIEW IF EXISTS customer_list CASCADE;
DROP VIEW IF EXISTS staff_list CASCADE;
DROP VIEW IF EXISTS actor_info CASCADE;

DROP FUNCTION IF EXISTS rewards_report(integer, numeric) CASCADE;
DROP FUNCTION IF EXISTS get_customer_balance(integer, timestamp without time zone) CASCADE;
DROP FUNCTION IF EXISTS inventory_held_by_customer(integer) CASCADE;
DROP FUNCTION IF EXISTS inventory_in_stock(integer) CASCADE;
DROP FUNCTION IF EXISTS film_in_stock(integer, integer) CASCADE;
DROP FUNCTION IF EXISTS film_not_in_stock(integer, integer) CASCADE;

-- Drop specific trigger dependencies
DROP TRIGGER IF EXISTS last_updated ON store CASCADE;
DROP TRIGGER IF EXISTS last_updated ON staff CASCADE;
DROP TRIGGER IF EXISTS last_updated ON inventory CASCADE;

-- Drop table partitions for payment (specific to postgres-sakila schema)
DROP TABLE IF EXISTS payment_p2007_01 CASCADE;
DROP TABLE IF EXISTS payment_p2007_02 CASCADE;
DROP TABLE IF EXISTS payment_p2007_03 CASCADE;
DROP TABLE IF EXISTS payment_p2007_04 CASCADE;
DROP TABLE IF EXISTS payment_p2007_05 CASCADE;
DROP TABLE IF EXISTS payment_p2007_06 CASCADE;


-- ==============================================================================
-- 2. DROP UNUSED TABLES
-- Remove components related to physical stores that are out of scope for streaming.
-- ==============================================================================
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS store CASCADE;
DROP TABLE IF EXISTS staff CASCADE;
DROP TABLE IF EXISTS film_text CASCADE; 


-- ==============================================================================
-- 3. RENAME CORE TABLES 
-- Map Sakila physical rental domains to Streaming domains.
-- ==============================================================================
ALTER TABLE film RENAME TO content;
ALTER TABLE customer RENAME TO users;
ALTER TABLE rental RENAME TO streaming_sessions;
ALTER TABLE category RENAME TO genres;
ALTER TABLE film_actor RENAME TO content_actors;
ALTER TABLE film_category RENAME TO content_genres;
ALTER TABLE payment RENAME TO subscription_payments;


-- ==============================================================================
-- 4. RENAME IDENTIFIERS (Primary Keys & Foreign Keys)
-- ==============================================================================
ALTER TABLE content RENAME COLUMN film_id TO content_id;
ALTER TABLE users RENAME COLUMN customer_id TO user_id;
ALTER TABLE content_actors RENAME COLUMN film_id TO content_id;
ALTER TABLE content_genres RENAME COLUMN film_id TO content_id;
ALTER TABLE genres RENAME COLUMN category_id TO genre_id;
ALTER TABLE content_genres RENAME COLUMN category_id TO genre_id;
ALTER TABLE subscription_payments RENAME COLUMN customer_id TO user_id;


-- ==============================================================================
-- 5. MODIFY EXISTING TABLES (Extend and Prune Columns)
-- ==============================================================================

-- Content Table (formerly "film")
ALTER TABLE content DROP COLUMN IF EXISTS rental_duration CASCADE;
ALTER TABLE content DROP COLUMN IF EXISTS rental_rate CASCADE;
ALTER TABLE content DROP COLUMN IF EXISTS replacement_cost CASCADE;
ALTER TABLE content ADD COLUMN type VARCHAR(20); -- MOVIE / SERIES

-- Users Table (formerly "customer")
-- Dropping store_id since physical stores are dropped
ALTER TABLE users DROP COLUMN IF EXISTS store_id CASCADE;
ALTER TABLE users ADD COLUMN subscription_status VARCHAR(20);
ALTER TABLE users ADD COLUMN hashed_password TEXT;

-- Streaming Sessions Table (formerly "rental")
ALTER TABLE streaming_sessions RENAME COLUMN rental_date TO start_time;
ALTER TABLE streaming_sessions RENAME COLUMN return_date TO end_time;
ALTER TABLE streaming_sessions RENAME COLUMN rental_id TO session_id;
ALTER TABLE streaming_sessions RENAME COLUMN customer_id TO user_id;

-- Remove dependencies on deleted tables
ALTER TABLE streaming_sessions DROP COLUMN IF EXISTS staff_id CASCADE;
ALTER TABLE streaming_sessions DROP COLUMN IF EXISTS inventory_id CASCADE;

-- Associate session directly with content since inventory was dropped
ALTER TABLE streaming_sessions ADD COLUMN content_id INT REFERENCES content(content_id);

-- Add Adaptive bitrate tracking and quality-of-experience metrics
ALTER TABLE streaming_sessions ADD COLUMN device VARCHAR(50);
ALTER TABLE streaming_sessions ADD COLUMN avg_bitrate_kbps INT;
ALTER TABLE streaming_sessions ADD COLUMN buffering_events INT;

-- Subscription Payments Table (formerly "payment")
-- Since payment now tracks recurring subscription charges, we drop staff and rental ties
ALTER TABLE subscription_payments DROP COLUMN IF EXISTS staff_id CASCADE;
ALTER TABLE subscription_payments DROP COLUMN IF EXISTS rental_id CASCADE;


-- ==============================================================================
-- 6. CREATE NEW FEATURE TABLES
-- ==============================================================================

-- Feature: Watch History
CREATE TABLE IF NOT EXISTS watch_history (
  history_id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
  content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
  watched_at TIMESTAMP,
  progress FLOAT
);

-- Feature: Personalized Recommendations (collaborative filtering via co-watch)
CREATE TABLE IF NOT EXISTS recommendation_metrics (
  content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
  related_content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
  co_watch_count INT DEFAULT 0,
  PRIMARY KEY (content_id, related_content_id)
);

-- Feature: Regional licensing windows
CREATE TABLE IF NOT EXISTS licenses (
  license_id SERIAL PRIMARY KEY,
  provider_name VARCHAR(100),
  region VARCHAR(50),
  start_date DATE,
  end_date DATE
);

-- Feature: Geo-restriction enforcement in availability
CREATE TABLE IF NOT EXISTS content_availability (
  content_id INT REFERENCES content(content_id) ON DELETE CASCADE,
  region VARCHAR(50),
  license_id INT REFERENCES licenses(license_id) ON DELETE CASCADE,
  start_date DATE,
  end_date DATE,
  PRIMARY KEY (content_id, region)
);

