-- Analytic queries

-- 1. Daily Active Users (DAU) & Total Session Volume
-- Groups by day to find unique traffic versus raw session traffic
SELECT 
    DATE(start_time) as watch_date,
    COUNT(DISTINCT user_id) as daily_active_users,
    COUNT(session_id) as total_sessions
FROM streaming_sessions
GROUP BY DATE(start_time)
ORDER BY watch_date DESC;


-- 2. Average Watch Time (Progress) by Content Type
-- Identifies completion rate of movies vs series
SELECT 
    c.title,
    c.type,
    ROUND(AVG(wh.progress)::numeric, 2) AS avg_completion_percentage,
    COUNT(wh.history_id) AS total_watches
FROM watch_history wh
JOIN content c ON wh.content_id = c.content_id
GROUP BY c.content_id, c.title, c.type
ORDER BY avg_completion_percentage DESC;


-- 3. Churn Risk Indicator
-- Identifies 'ACTIVE' paying users who haven't successfully streamed anything in > 30 days
SELECT 
    u.user_id,
    u.first_name,
    u.email,
    u.subscription_status,
    MAX(ss.start_time) as last_streamed_date,
    CURRENT_DATE - DATE(MAX(ss.start_time)) as days_inactive
FROM users u
LEFT JOIN streaming_sessions ss ON u.user_id = ss.user_id
WHERE u.subscription_status = 'ACTIVE'
GROUP BY u.user_id, u.first_name, u.email, u.subscription_status
HAVING (CURRENT_DATE - DATE(MAX(ss.start_time)) > 30) OR MAX(ss.start_time) IS NULL
ORDER BY days_inactive DESC;


-- 4. Top Content by Demographic Region
-- Deep JOIN from watch history through user addresses to map geographical heatmaps of content
SELECT 
    co.country AS region,
    c.title AS highest_watched_content,
    COUNT(wh.history_id) AS total_views
FROM watch_history wh
JOIN users u ON wh.user_id = u.user_id
JOIN address a ON u.address_id = a.address_id
JOIN city city ON a.city_id = city.city_id
JOIN country co ON city.country_id = co.country_id
JOIN content c ON wh.content_id = c.content_id
GROUP BY co.country, c.title
ORDER BY total_views DESC;


-- 5. Recommendation-ready Co-watch Matrix
-- Machine Learning prep query showing content correlation
SELECT 
    c1.title AS content_a,
    c2.title AS content_b,
    rm.co_watch_count AS times_watched_by_same_user
FROM recommendation_metrics rm
JOIN content c1 ON rm.content_id = c1.content_id
JOIN content c2 ON rm.related_content_id = c2.content_id
ORDER BY rm.co_watch_count DESC
LIMIT 10;


-- 6. Retention Cohort Query
-- Evaluates marketing signup cohorts to see which month produces the most loyal, active users
SELECT 
    TO_CHAR(create_date, 'YYYY-MM') as signup_cohort_month,
    COUNT(*) as total_signups,
    SUM(CASE WHEN subscription_status = 'ACTIVE' THEN 1 ELSE 0 END) as retained_active_users,
    ROUND(SUM(CASE WHEN subscription_status = 'ACTIVE' THEN 1 ELSE 0 END)::numeric / COUNT(*) * 100, 2) as retention_percentage
FROM users
GROUP BY TO_CHAR(create_date, 'YYYY-MM')
ORDER BY signup_cohort_month DESC;
