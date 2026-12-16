WITH OTT_Combined AS
(
SELECT
	show_id AS Content_ID,
	'Netflix' AS Platform,
	type AS Content_Type,
	title AS Title,
	director AS Director,
	cast AS Cast,
	country AS Country,
	date_added AS Date_Added,
	release_year AS Release_Year,
	rating AS Age_Rating,
	duration AS Duration,
	listed_in AS Genre,
	description AS Description
FROM dbo.stage_netflix

UNION ALL

SELECT
	show_id AS Content_ID,
	'Amazon Prime' AS Platform,
	type AS Content_Type,
	title AS Title,
	director AS Director,
	cast AS Cast,
	country AS Country,
	date_added AS Date_Added,
	release_year AS Release_Year,
	rating AS Age_Rating,
	duration AS Duration,
	listed_in AS Genre,
	description AS Description
FROM dbo.stage_amazon_prime

UNION ALL

SELECT
	show_id AS Content_ID,
	'Hotstar' AS Platform,
	type AS Content_Type,
	title AS Title,
	director AS Director,
	cast AS Cast,
	country AS Country,
	date_added AS Date_Added,
	release_year AS Release_Year,
	rating AS Age_Rating,
	duration AS Duration,
	listed_in AS Genre,
	description AS Description
FROM dbo.stage_hotstar

UNION ALL

SELECT
	show_id AS Content_ID,
	'Hulu' AS Platform,
	type AS Content_Type,
	title AS Title,
	director AS Director,
	cast AS Cast,
	country AS Country,
	date_added AS Date_Added,
	release_year AS Release_Year,
	rating AS Age_Rating,
	duration AS Duration,
	listed_in AS Genre,
	description AS Description
FROM dbo.stage_hulu
)

SELECT Platform,
	   COUNT(*) AS [Total records]
FROM OTT_Combined
GROUP BY Platform
ORDER BY [Total records] DESC;
