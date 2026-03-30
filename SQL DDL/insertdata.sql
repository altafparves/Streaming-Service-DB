-- ==============================================================================
-- INSERT SAMPLE DATA 
-- ==============================================================================

-- 1. Languages (3 rows)
INSERT INTO language (name) VALUES ('English'), ('Spanish'), ('Indonesian');

-- 2. Genres (4 rows)
INSERT INTO genres (name) VALUES ('Action'), ('Sci-Fi'), ('Drama'), ('Comedy');

-- 3. Content (5 rows)
INSERT INTO content (title, description, release_year, language_id, length, rating, type) VALUES
('The Matrix', 'Hacker learns true reality.', 1999, 1, 136, 'R', 'MOVIE'),
('Stranger Things', 'Supernatural forces in Hawkins.', 2016, 1, 50, 'TV-14', 'SERIES'),
('Gadis Kretek', 'A journey for the perfect clove cigarette.', 2023, 3, 60, 'TV-MA', 'SERIES'),
('Spider-Man', 'Teenager becomes Spider-Man.', 2018, 1, 117, 'PG', 'MOVIE'),
('Dune', 'Feudal noble family controls desert planet.', 2021, 1, 155, 'PG-13', 'MOVIE');

-- Map Content to Genres (4 rows)
INSERT INTO content_genres (content_id, genre_id) VALUES
(1, 1), (1, 2), (2, 2), (3, 3);

-- 4. Locations (Countries, Cities, Addr) - (5 rows total)
INSERT INTO country (country) VALUES ('United States'), ('Indonesia');
INSERT INTO city (city, country_id) VALUES ('New York', 1), ('Jakarta', 2);
INSERT INTO address (address, city_id, postal_code) VALUES 
('123 Broadway', 1, '10001'), 
('Jalan Sudirman', 2, '12190');

-- 5. Users (4 rows)
INSERT INTO users (first_name, last_name, email, address_id, subscription_status, hashed_password, create_date) VALUES
('Nalen', 'Sadewa', 'nalen@example.com', 1, 'ACTIVE', 'hashed_123', '2023-01-15'),
('Budi', 'Santoso', 'budi@example.com', 2, 'CANCELLED', 'hashed_456', '2023-02-10'),
('Siti', 'Aminah', 'siti@example.com', 2, 'ACTIVE', 'hashed_789', '2024-03-01'),
('John', 'Doe', 'john@example.com', 1, 'PAUSED', 'hashed_abc', '2024-03-05');

-- 6. Streaming Sessions (5 rows)
INSERT INTO streaming_sessions (user_id, content_id, start_time, end_time, device, avg_bitrate_kbps, buffering_events) VALUES
(1, 2, '2024-03-10 20:00:00', '2024-03-10 20:50:00', 'Smart TV', 4500, 0),
(1, 1, '2024-03-11 21:00:00', '2024-03-11 23:16:00', 'Mobile', 1500, 4),
(2, 3, '2024-01-15 18:00:00', '2024-01-15 19:00:00', 'Web Browser', 5000, 0),
(3, 4, '2024-03-05 14:00:00', '2024-03-05 15:57:00', 'Smart TV', 3500, 1),
(1, 5, '2024-03-30 14:00:00', '2024-03-30 14:20:00', 'Mobile', 2000, 2);

-- 7. Watch History (5 rows)
INSERT INTO watch_history (user_id, content_id, watched_at, progress) VALUES
(1, 2, '2024-03-10 20:50:00', 100.0), -- Finished Episode
(1, 1, '2024-03-11 23:16:00', 100.0), -- Finished Movie
(2, 3, '2024-01-15 19:00:00', 100.0), -- Finished Episode
(3, 4, '2024-03-05 15:57:00', 100.0), -- Finished Movie
(1, 5, '2024-03-30 14:20:00', 15.0);  -- Quit Movie early (15%)

-- 8. Recommendation Metrics (3 rows)
INSERT INTO recommendation_metrics (content_id, related_content_id, co_watch_count) VALUES
(1, 2, 150),
(1, 4, 85),
(2, 3, 200);

-- 9. Licensing and Availability (4 rows)
INSERT INTO licenses (provider_name, region, start_date, end_date) VALUES 
('Warner Bros', 'US', '2023-01-01', '2026-12-31'),
('Netflix Originals', 'Global', '2020-01-01', '2030-01-01');

INSERT INTO content_availability (content_id, region, license_id, start_date, end_date) VALUES
(1, 'US', 1, '2023-01-01', '2026-12-31'),
(2, 'Global', 2, '2020-01-01', '2030-01-01');
