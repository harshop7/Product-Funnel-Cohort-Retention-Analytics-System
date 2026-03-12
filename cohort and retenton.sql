-- FIRST PURCHASE PER USER
CREATE VIEW user_first_purchase AS
SELECT
    user_id,
    MIN(event_date) AS first_purchase_date
FROM user_events
WHERE event_type = 'purchase'
GROUP BY user_id;


-- COHORT MONTH & ACTIVITY MONTH
CREATE VIEW cohort_activity AS
SELECT
    e.user_id,
    DATE_FORMAT(f.first_purchase_date, '%Y-%m-01') AS cohort_month,
    DATE_FORMAT(e.event_date, '%Y-%m-01') AS activity_month
FROM user_events e
JOIN user_first_purchase f
  ON e.user_id = f.user_id
WHERE e.event_type = 'purchase';

-- CREATING MONTH INDEX(0,1,2,3...)
CREATE VIEW cohort_index AS
SELECT
    *,
    TIMESTAMPDIFF(
        MONTH,
        cohort_month,
        activity_month
    ) AS month_index
FROM cohort_activity;

-- RETENTION TABLE
CREATE VIEW cohort_retention AS
SELECT
    cohort_month,
    month_index,
    COUNT(DISTINCT user_id) AS users
FROM cohort_index
GROUP BY cohort_month, month_index;

