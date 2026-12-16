CREATE DATABASE OTT_Analytics;
USE OTT_Analytics;

-----VALIDATING DATA----------
SELECT COUNT(*) AS Total_Records
FROM dbo.stage_amazon_prime;

SELECT COUNT(*) AS Total_Records
FROM dbo.stage_netflix;

SELECT COUNT(*) AS Total_Records
FROM dbo.stage_hotstar;

SELECT COUNT(*) AS Total_Records
FROM dbo.stage_hulu;

-----VALIDATING 4 TABLES TOGETHER-----
SELECT 'Netflix' AS Platform,
		COUNT(*) AS Total_Records
FROM dbo.stage_netflix

UNION ALL

SELECT 'Amazon Prime' AS Platform,
		COUNT(*) AS Total_Records
FROM dbo.stage_amazon_prime

UNION ALL

SELECT 'Hotstar' AS Platform,
		COUNT(*) AS Total_Records
FROM dbo.stage_hotstar

UNION ALL

SELECT 'Hulu' AS Platform,
		COUNT(*) AS Total_Records
FROM dbo.stage_hulu;


