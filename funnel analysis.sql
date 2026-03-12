-- HOW MANY USER REACH EACH STAGE
SELECT
  event_type,
  COUNT(DISTINCT user_id) AS users
FROM user_events
WHERE event_type IN ('view', 'add_to_cart', 'purchase')
GROUP BY event_type;


-- SEQUENTIAL FUNNEL CONVERSION
WITH views AS (
  SELECT user_id, MIN(event_time) AS view_time
  FROM user_events
  WHERE event_type = 'view'
  GROUP BY user_id
),
cart AS (
  SELECT user_id, MIN(event_time) AS cart_time
  FROM user_events
  WHERE event_type = 'add_to_cart'
  GROUP BY user_id
),
purchase AS (
  SELECT user_id, MIN(event_time) AS purchase_time
  FROM user_events
  WHERE event_type = 'purchase'
  GROUP BY user_id
)

SELECT
  COUNT(DISTINCT v.user_id) AS viewed,
  COUNT(DISTINCT c.user_id) AS added_to_cart,
  COUNT(DISTINCT p.user_id) AS purchased
FROM views v
LEFT JOIN cart c 
  ON v.user_id = c.user_id AND c.cart_time > v.view_time
LEFT JOIN purchase p
  ON c.user_id = p.user_id AND p.purchase_time > c.cart_time;


-- CONVERSION RATES
SELECT
  viewed,
  added_to_cart,
  purchased,
  ROUND(added_to_cart*100.0/viewed,2) AS view_to_cart_rate,
  ROUND(purchased*100.0/added_to_cart,2) AS cart_to_purchase_rate
FROM (
   -- put previous funnel query here
   WITH views AS (
  SELECT user_id, MIN(event_time) AS view_time
  FROM user_events
  WHERE event_type = 'view'
  GROUP BY user_id
),
cart AS (
  SELECT user_id, MIN(event_time) AS cart_time
  FROM user_events
  WHERE event_type = 'add_to_cart'
  GROUP BY user_id
),
purchase AS (
  SELECT user_id, MIN(event_time) AS purchase_time
  FROM user_events
  WHERE event_type = 'purchase'
  GROUP BY user_id
)

SELECT
  COUNT(DISTINCT v.user_id) AS viewed,
  COUNT(DISTINCT c.user_id) AS added_to_cart,
  COUNT(DISTINCT p.user_id) AS purchased
FROM views v
LEFT JOIN cart c 
  ON v.user_id = c.user_id AND c.cart_time > v.view_time
LEFT JOIN purchase p
  ON c.user_id = p.user_id AND p.purchase_time > c.cart_time
) t;


-- FUNNEL BY CATEGORY, DEVICE
SELECT
  category,
  COUNT(DISTINCT CASE WHEN event_type='view' THEN user_id END) AS viewed,
  COUNT(DISTINCT CASE WHEN event_type='add_to_cart' THEN user_id END) AS cart,
  COUNT(DISTINCT CASE WHEN event_type='purchase' THEN user_id END) AS purchase
FROM user_events
GROUP BY category;




