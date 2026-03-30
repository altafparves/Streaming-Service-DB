# Streaming Platform Database Design: Final Report

## 1. Table Mapping (Sakila to Modern Streaming Schema)

| Sakila Table | Action | New Streaming Schema | Notes on Transformation |
|-------------|--------|----------------------|-------------------------|
| `film` | Rename / Modify | `content` | Removed `rental_duration`, `rental_rate`. Added `type` (MOVIE/SERIES). |
| `customer` | Rename / Modify | `users` | Dropped physical `store_id`. Added `subscription_status` and `hashed_password`. |
| `rental` | Rename / Modify | `streaming_sessions` | Transformed physical DVD rentals into digital sessions. `rental_date` became `start_time`. Added `device`, `avg_bitrate`, `buffering_events`. Dropped `staff_id` and `inventory_id`. Linked directly to `content`. |
| `payment` | Drop | N/A | Subscription models use recurring billing, rendering individual rental payments obsolete. |
| `category` | Rename | `genres` | Minor terminology update to match modern UI/UX streaming standards. |
| `inventory`, `store`, `staff` | Drop | N/A | Completely removed. A digital streaming service has no physical stock tracking or store clerks. |
| (New Feature) | Create | `watch_history` | Tracks asynchronous watch progress per user, essential for "Continue Watching" UI. |
| (New Feature) | Create | `licenses` & `availability` | Implements geo-restrictions and regional licensing logic, a strict legal requirement for streaming. |
| (New Feature) | Create | `recommendation_metrics` | Pre-aggregated co-watch matrix for machine-learning recommendation engines. |


*(Insert your ERD Image here)*

*(Paste your SQL DDL `schema.sql` code here)*

*(Paste your Example Queries and Screenshots here)*


## 2. Design Choices, Tradeoffs, and Indexing Rationale

**Normalization Tradeoffs:**
The schema is rigorously normalized to 3NF logic (particularly in the geography tables like `city` and `country` mapped to `address` mapped to `users`), to prevent insertion anomalies and save database space. However, for the `recommendation_metrics` table, we made a conscious tradeoff to **denormalize** by using pre-aggregated `co_watch_count` values. This avoids running heavy matrix-multiplication queries across billions of `watch_history` rows in real-time, greatly speeding up page load times on the frontend.

**Indexing & Partitioning Strategy for Analytic Workloads:**
We added critical indexes specifically targeting our heaviest analytic queries in our code:
1. `idx_streaming_start` on `streaming_sessions(start_time)`: Optimizes our time-series Daily Active Users (DAU) and Churn tracking queries against millions of stream records.
2. `idx_users_status` on `users(subscription_status)`: Accelerates financial reporting for Active vs Cancelled revenue checks.
3. `idx_content_type` on `content(type)`: Speeds up our media library catalog aggregations (e.g., Movie vs Series splits).

## 3. Privacy & Legal Considerations (Compliance)

1. **PII Minimization**: Moving away from Sakila's legacy design, we strictly hashed passwords (`hashed_password TEXT`) instead of ever storing plaintext credentials, minimizing the footprint of user personally identifiable information.
2. **Data Retention Tradeoffs**: By isolating `streaming_sessions` from `users`, we can easily configure automated scripts to purge or anonymize event-level playback data after 90 days to comply with EU GDPR storage limitations, while still securely preserving the core user account intact.
3. **Regional Geo-Restrictions**: The implementation of our two completely custom tables (`content_availability` and `licenses`) guarantees strict compliance with international copyright laws. By linking streaming events against explicit regional legal windows, we prevent users in unauthorized jurisdictions from bypassing legal licensing restrictions.
