CREATE DATABASE job_data_analytics;

USE job_data_analytics;

CREATE TABLE job_data(
	ds Date,
    job_id INT,
    actor_id INT,
    event VARCHAR(512),
    language VARCHAR(512),
    time_spent INT,
    org	VARCHAR(512)
);

INSERT INTO job_data (ds, job_id, actor_id, event, language, time_spent, org) 
	 VALUES ('2020-11-30', 21, 1001, 'skip', 'English', 15, 'A'),
			('2020-11-30', 22, 1006, 'transfer', 'Arabic', 25, 'B'),
			('2020-11-29', 23, 1003, 'decision', 'Persian', 20, 'C'),
			('2020-11-28', 23, 1005, 'transfer', 'Persian', 22, 'D'),
			('2020-11-28', 25, 1002, 'decision', 'Hindi', 11, 'B'),
			('2020-11-27', 11, 1007, 'decision', 'French', 104, 'D'),
			('2020-11-26', 23, 1004, 'skip', 'Persian', 56, 'A'),
			('2020-11-25', 20, 1003, 'transfer', 'Italian', 45, 'C');
            
SELECT * FROM job_data;

/*A. Jobs Reviewed Over Time */
SELECT 
    ds As Date,   
    COUNT(job_id) AS Joint_Job_Id,  -- Date of the review
    ROUND((SUM(time_spent) / 3600), 2) AS Total_Spent_Hr,   -- Hour of the review
    ROUND((COUNT(job_id) / (SUM(time_spent) / 3600)), 2) AS JobReview_Hr_day
FROM 
    job_data
WHERE 
    ds >= '2020-11-01' AND ds < '2020-12-01'  
GROUP BY 
    ds                               
ORDER BY 
    ds;                      

/* B. Throughput Analysis */
SELECT 
    ds AS Dates,  -- Date of the event
    ROUND(COUNT(event) / SUM(time_spent), 2) AS Daily_avg_throughput  -- Average throughput per day
FROM 
    job_data
GROUP BY 
    ds  -- Group by each day (ds)
ORDER BY 
    ds ASC;  -- Order by date in ascending order

/* C. Language Share Analysis*/
SELECT 
    language,
    ROUND(100 * COUNT(*) / jd.total, 2) AS Percentage,
    jd.total
FROM 
    job_data
CROSS JOIN
    (SELECT COUNT(*) AS total FROM job_data) AS jd
GROUP BY 
    language, jd.total;

SELECT 
    language,
    ROUND(100 * COUNT(*) / jd.total, 2) AS Percentage_Share,
    jd.total
FROM 
    job_data
JOIN
    (SELECT COUNT(*) AS total
     FROM job_data
     WHERE ds >= CURDATE() - INTERVAL 30 DAY) AS jd
ON 1=1
WHERE 
    ds >= CURDATE() - INTERVAL 30 DAY
GROUP BY 
    language, jd.total
ORDER BY 
    Percentage_Share DESC;
    
/* D. Duplicate Rows Detection */
SELECT 
    job_id, 
    COUNT(*) AS Duplicate
FROM 
    job_data
GROUP BY 
   job_id
HAVING 
    COUNT(*) > 1;


