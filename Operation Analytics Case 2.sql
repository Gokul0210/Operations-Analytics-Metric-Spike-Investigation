CREATE DATABASE Project3;

use Project3;

CREATE TABLE users(
	user_id int,
    created_at VARCHAR(100),
    company_id INT,
    language VARCHAR(50),
    activated_at VARCHAR(100),
    state VARCHAR(50));
	
SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/users.csv"
INTO TABLE users
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

select * from users;

ALTER TABLE users ADD COLUMN temp_created_at datetime;

UPDATE users SET temp_created_at = STR_TO_DATE(created_at, '%d-%m-%Y %H:%i');

ALTER TABLE users DROP COLUMN created_at;

ALTER TABLE users CHANGE COLUMN temp_created_at created_at DATETIME;

CREATE TABLE events(
	user_id int,
    occured_at VARCHAR(100),
    event_type VARCHAR(100),
    event_name VARCHAR(100),
    location VARCHAR(50),
    device VARCHAR(100),
    user_type INT
    );
    
LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/events.csv"
INTO TABLE events
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

desc events;

SELECT * FROM events;

ALTER TABLE events ADD COLUMN temp_occured_at datetime;

UPDATE events SET temp_occured_at = STR_TO_DATE(occured_at, '%d-%m-%Y %H:%i');

ALTER TABLE events DROP COLUMN occured_at;

ALTER TABLE events CHANGE COLUMN temp_occured_at occured_at DATETIME;

CREATE TABLE email_events(
	user_id INT,
    occured_at VARCHAR(100),
    action VARCHAR(100),
    user_type INT
    );
    
LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/email_events.csv"
INTO TABLE email_events
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT * FROM email_events;

# Case Study 2: Investigating Metric Spike
/* A. Weekly User Engagement */

SELECT
    EXTRACT(WEEK FROM occured_at) AS week,  -- Extract year from the date
    COUNT(DISTINCT user_id) AS user_engagement                -- Count unique users
FROM
    events
WHERE
    event_type = 'engagement'               -- Filter by engagement event type
GROUP BY
    week              -- Group by week
ORDER BY
    week;         -- Order by week 

/* B. User Growth Analysis */
WITH active_users AS(
	SELECT
		EXTRACT(YEAR FROM created_at) AS year,                 -- Extract the year from the creation date
		EXTRACT(WEEK FROM created_at) AS week,                 -- Extract the week from the creation date
		COUNT(DISTINCT user_id) AS users                  -- Count the number of new users for the week
	FROM users
	GROUP BY year, week
)

SELECT 
	year,
    week,
    users,
    SUM(users) OVER (ORDER BY year, week) AS user_growth
FROM active_users  
ORDER BY year, week;                  


/* C. Weekly Retention Analysis */
SELECT 
    first_login_week AS "week_numbers",  -- Renaming for clarity
    SUM(CASE WHEN week_number=0 THEN 1 ELSE 0 END) AS "week_0",
    SUM(CASE WHEN week_number=1 THEN 1 ELSE 0 END) AS "week_1",
    SUM(CASE WHEN week_number=2 THEN 1 ELSE 0 END) AS "week_2",
    SUM(CASE WHEN week_number=3 THEN 1 ELSE 0 END) AS "week_3",
    SUM(CASE WHEN week_number=4 THEN 1 ELSE 0 END) AS "week_4",
    SUM(CASE WHEN week_number=5 THEN 1 ELSE 0 END) AS "week_5",
    SUM(CASE WHEN week_number=6 THEN 1 ELSE 0 END) AS "week_6",
    SUM(CASE WHEN week_number=7 THEN 1 ELSE 0 END) AS "week_7",
    SUM(CASE WHEN week_number=8 THEN 1 ELSE 0 END) AS "week_8",
    SUM(CASE WHEN week_number=9 THEN 1 ELSE 0 END) AS "week_9",
    SUM(CASE WHEN week_number=10 THEN 1 ELSE 0 END) AS "week_10",
    SUM(CASE WHEN week_number=11 THEN 1 ELSE 0 END) AS "week_11",
    SUM(CASE WHEN week_number=12 THEN 1 ELSE 0 END) AS "week_12",
    SUM(CASE WHEN week_number=13 THEN 1 ELSE 0 END) AS "week_13",
    SUM(CASE WHEN week_number=14 THEN 1 ELSE 0 END) AS "week_14",
    SUM(CASE WHEN week_number=15 THEN 1 ELSE 0 END) AS "week_15",
    SUM(CASE WHEN week_number=16 THEN 1 ELSE 0 END) AS "week_16",
    SUM(CASE WHEN week_number=17 THEN 1 ELSE 0 END) AS "week_17",
    SUM(CASE WHEN week_number=18 THEN 1 ELSE 0 END) AS "week_18"
FROM (
    SELECT
        s.user_id,
        s.login_week,
        t.first_login_week,  -- Renaming for clarity
        s.login_week - t.first_login_week AS week_number
    FROM (
        SELECT
            user_id,
            EXTRACT(WEEK FROM occured_at) AS login_week
        FROM
            events
        GROUP BY
            user_id, login_week
    ) s
    JOIN (
        SELECT
            user_id,
            MIN(EXTRACT(WEEK FROM occured_at)) AS first_login_week  -- Renaming for clarity
        FROM
            events
        GROUP BY
            user_id
    ) t
    ON s.user_id = t.user_id
) sub
GROUP BY first_login_week  -- Using the new alias
ORDER BY first_login_week;  -- Ensuring the order is based on first login week

/* D. Weekly Engagement Per Device */
SELECT 
    EXTRACT(WEEK FROM occured_at) AS week,  -- Extract the week number
    COUNT(DISTINCT CASE WHEN e.device = 'dell inspiron notebook' AND e.event_type = 'engagement' THEN e.user_id END) AS dell_inspiron_notebook,
    COUNT(DISTINCT CASE WHEN e.device = 'iphone 5' AND e.event_type = 'engagement' THEN e.user_id END) AS iphone_5,
    COUNT(DISTINCT CASE WHEN e.device = 'iphone 4s' AND e.event_type = 'engagement' THEN e.user_id END) AS iphone_4s,
    COUNT(DISTINCT CASE WHEN e.device = 'windows surface' AND e.event_type = 'engagement' THEN e.user_id END) AS windows_surface,
    COUNT(DISTINCT CASE WHEN e.device = 'macbook air' AND e.event_type = 'engagement' THEN e.user_id END) AS macbook_air,
    COUNT(DISTINCT CASE WHEN e.device = 'iphone 5s' AND e.event_type = 'engagement' THEN e.user_id END) AS iphone_5s,
    COUNT(DISTINCT CASE WHEN e.device = 'macbook pro' AND e.event_type = 'engagement' THEN e.user_id END) AS macbook_pro,
    COUNT(DISTINCT CASE WHEN e.device = 'kindle fire' AND e.event_type = 'engagement' THEN e.user_id END) AS kindle_fire,
    COUNT(DISTINCT CASE WHEN e.device = 'ipad mini' AND e.event_type = 'engagement' THEN e.user_id END) AS ipad_mini,
    COUNT(DISTINCT CASE WHEN e.device = 'nexus 7' AND e.event_type = 'engagement' THEN e.user_id END) AS nexus_7,
    COUNT(DISTINCT CASE WHEN e.device = 'nexus 5' AND e.event_type = 'engagement' THEN e.user_id END) AS nexus_5,
    COUNT(DISTINCT CASE WHEN e.device = 'samsung galaxy s4' AND e.event_type = 'engagement' THEN e.user_id END) AS samsung_galaxy_s4,
    COUNT(DISTINCT CASE WHEN e.device = 'lenovo thinkpad' AND e.event_type = 'engagement' THEN e.user_id END) AS lenovo_thinkpad,
    COUNT(DISTINCT CASE WHEN e.device = 'samsung galaxy tablet' AND e.event_type = 'engagement' THEN e.user_id END) AS samsung_galaxy_tablet,
    COUNT(DISTINCT CASE WHEN e.device = 'acer aspire notebook' AND e.event_type = 'engagement' THEN e.user_id END) AS acer_aspire_notebook,
    COUNT(DISTINCT CASE WHEN e.device = 'asus chromebook' AND e.event_type = 'engagement' THEN e.user_id END) AS asus_chromebook,
    COUNT(DISTINCT CASE WHEN e.device = 'samsung galaxy note' AND e.event_type = 'engagement' THEN e.user_id END) AS samsung_galaxy_note,
    COUNT(DISTINCT CASE WHEN e.device = 'mac mini' AND e.event_type = 'engagement' THEN e.user_id END) AS mac_mini,
    COUNT(DISTINCT CASE WHEN e.device = 'hp pavillon desktop' AND e.event_type = 'engagement' THEN e.user_id END) AS hp_pavillon_desktop,
    COUNT(DISTINCT CASE WHEN e.device = 'ipad air' AND e.event_type = 'engagement' THEN e.user_id END) AS ipad_air,
    COUNT(DISTINCT CASE WHEN e.device = 'htc one' AND e.event_type = 'engagement' THEN e.user_id END) AS htc_one,
    COUNT(DISTINCT CASE WHEN e.device = 'amazon fire phone' AND e.event_type = 'engagement' THEN e.user_id END) AS amazon_fire_phone,
    COUNT(DISTINCT CASE WHEN e.device = 'nokia lumia 635' AND e.event_type = 'engagement' THEN e.user_id END) AS nokia_lumia_635,
    COUNT(DISTINCT CASE WHEN e.device = 'dell inspiron desktop' AND e.event_type = 'engagement' THEN e.user_id END) AS dell_inspiron_desktop
FROM 
    events e
GROUP BY 
    week  -- Group by week
ORDER BY 
    week;  -- Order by week number
    
/* E. Email Engagement Analysis */
SELECT
    100.0 * SUM(CASE WHEN derived_action = 'email_open' THEN 1 ELSE 0 END) /
    NULLIF(SUM(CASE WHEN derived_action = 'email_sent' THEN 1 ELSE 0 END), 0) AS email_open_rate,
    
    100.0 * SUM(CASE WHEN derived_action = 'email_clicked' THEN 1 ELSE 0 END) /
    NULLIF(SUM(CASE WHEN derived_action = 'email_sent' THEN 1 ELSE 0 END), 0) AS email_clicked_rate
FROM
    (SELECT *,
        CASE 
            WHEN action IN ('sent_weekly_digest', 'sent_reengagement_email') THEN 'email_sent'
            WHEN action = 'email_open' THEN 'email_open'
            WHEN action = 'email_clickthrough' THEN 'email_clicked'
            ELSE NULL
        END AS derived_action
    FROM project3.email_events
    ) a;
