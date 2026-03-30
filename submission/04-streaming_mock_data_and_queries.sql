-- ==============================================================================
-- 1. UPDATE EXISTING SAKILA DATA FOR NEW COLUMNS
-- ==============================================================================

-- Assign 'MOVIE' or 'SERIES' randomly/logically to the content table
UPDATE content SET type = 'SERIES' WHERE length > 120 OR content_id % 5 = 0;
UPDATE content SET type = 'MOVIE' WHERE type IS NULL;

-- Give some active users a subscription status and dummy password
UPDATE users 
SET subscription_status = 'ACTIVE', 
    hashed_password = 'hashed_dummy_password_xyz' 
WHERE active = 1;

UPDATE users 
SET subscription_status = 'CANCELLED' 
WHERE active = 0;

-- Update some streaming sessions (formerly rentals) with device and QoE metrics
UPDATE streaming_sessions 
SET device = 'Smart TV', avg_bitrate_kbps = 4500, buffering_events = 0 
WHERE session_id % 3 = 0;

UPDATE streaming_sessions 
SET device = 'Mobile', avg_bitrate_kbps = 1500, buffering_events = 3 
WHERE session_id % 3 = 1;

UPDATE streaming_sessions 
SET device = 'Web Browser', avg_bitrate_kbps = 3000, buffering_events = 1 
WHERE session_id % 3 = 2;


-- ==============================================================================
-- 2. INSERT MOCK DATA INTO NEW FEATURE TABLES
-- ==============================================================================

-- insert mock licenses
INSERT INTO licenses (provider_name, region, start_date, end_date) VALUES 
('Warner Bros', 'US', '2023-01-01', '2026-12-31'),
('Universal', 'UK', '2023-05-01', '2027-05-01'),
('Sony Pictures', 'Global', '2024-01-01', '2030-01-01');

-- insert content availability (mapping content to regions)
INSERT INTO content_availability (content_id, region, license_id, start_date, end_date) VALUES
(1, 'US', 1, '2025-01-01', '2026-12-31'),
(1, 'UK', 2, '2024-05-01', '2027-05-01'),
(2, 'Global', 3, '2024-01-01', '2030-01-01'),
(3, 'US', 1, '2025-01-01', '2026-12-31');

-- insert watch history (assuming users 1,2 and content 1,2,3 exist)
INSERT INTO watch_history (user_id, content_id, watched_at, progress) VALUES
(1, 1, '2025-10-15 20:00:00', 100.0),  -- User 1 finished content 1
(1, 2, '2025-10-16 21:00:00', 45.5),   -- User 1 halfway through content 2
(2, 1, '2025-10-15 22:00:00', 100.0),  -- User 2 finished content 1
(2, 3, '2025-10-17 19:00:00', 10.0);   -- User 2 started content 3

-- insert recommendation metrics (Collaborative filtering co-watch counts)
INSERT INTO recommendation_metrics (content_id, related_content_id, co_watch_count) VALUES
(1, 2, 150),
(1, 3, 85),
(2, 3, 200);
