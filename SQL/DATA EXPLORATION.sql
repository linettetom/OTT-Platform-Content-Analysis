--------Netflix------------

SELECT COUNT(*) AS Total_records    /****total no of records******/
FROM dbo.stage_netflix;


-----------TV Shows & Movies count------
SELECT type AS 'Content category',COUNT(*) AS Total_count 
FROM dbo.stage_netflix
GROUP BY type;


-----missing director info-----
SELECT COUNT(*) AS Missing_director_count
FROM dbo.stage_netflix
WHERE director IS NULL;


-----Top 5 countries contributing most-----
SELECT TOP 5 country,
	   count(*) AS Total_no
FROM dbo.stage_netflix
WHERE country IS NOT NULL
GROUP BY country
ORDER BY Total_no DESC;


-----Titles released in each year--------
SELECT release_year AS [Released Year],
	   COUNT(title) AS Total_no
FROM dbo.stage_netflix
GROUP BY release_year 
ORDER BY release_year ASC;


------Top 10 directors------
SELECT TOP 10 director AS [Director Name],
	   COUNT(*) AS Title_count
FROM dbo.stage_netflix
WHERE director IS NOT NULL
GROUP BY director
ORDER BY Title_count DESC;


--------Year & month wise titles---------
SELECT YEAR(TRY_CONVERT(date,date_added)) AS Year,
	   DATENAME(MONTH,TRY_CONVERT(date,date_added)) AS Month,
	   COUNT(*) AS [Total no of titles]
FROM dbo.stage_netflix
WHERE TRY_CONVERT(date,date_added) IS NOT NULL
GROUP BY YEAR(TRY_CONVERT(date,date_added)),
		 DATENAME(MONTH,TRY_CONVERT(date,date_added)),
		 MONTH(TRY_CONVERT(date,date_added))
ORDER BY YEAR(TRY_CONVERT(date,date_added)) ASC,
		 MONTH(TRY_CONVERT(date,date_added)) ASC;


----------Year wise no of TV shows & Movies---------
SELECT YEAR(TRY_CONVERT(date,date_added)) AS Year,
	   type as [Content category],
	   COUNT(*) AS Total_content
FROM dbo.stage_netflix
WHERE YEAR(TRY_CONVERT(date,date_added)) IS NOT NULL
GROUP BY YEAR(TRY_CONVERT(date,date_added)),type
ORDER BY YEAR(TRY_CONVERT(date,date_added)) ASC,
	     Total_content DESC;


---------Percentage contibution of Movies & TV Shows---------
SELECT type AS [Content category],
	   CONCAT(
		      CAST(
					COUNT(*)*100.0/MAX(temp.Total_count)
					AS DECIMAL(10,2)
				  )
			,'%'
			) AS [Contribution]
FROM dbo.stage_netflix
CROSS JOIN 
	  (
		SELECT COUNT(*) AS Total_count FROM dbo.stage_netflix
	  ) AS temp
GROUP BY type;


-------------Rating analysis---------
SELECT rating,
	   SUM(CASE WHEN type='Movie' THEN 1 ELSE 0 END) AS Movies,
	   SUM(CASE WHEN type='TV Show' THEN 1 ELSE 0 END) AS [TV Shows],
	   COUNT(*) AS [Total No]
FROM dbo.stage_netflix
GROUP BY rating;


---------Top 5 rating analysis--------
SELECT TOP 5 rating,
	   SUM(CASE WHEN type='Movie' THEN 1 ELSE 0 END) AS Movies,
	   SUM(CASE WHEN type='TV Show' THEN 1 ELSE 0 END) AS [TV Shows],
	   COUNT(*) AS [Total No]
FROM dbo.stage_netflix
GROUP BY rating
ORDER BY [Total No] DESC;


-----Top 5 Directors by Movie count------
SELECT TOP 5 director AS Directors,
	   COUNT(*) AS Movies
FROM dbo.stage_netflix
WHERE type='Movie' AND
	  director IS NOT NULL
GROUP BY director
ORDER BY Movies DESC;


----String split to find top 10 genres-----
SELECT TOP 10 TRIM(value) AS [Genres],
	   COUNT(*) AS Number
FROM dbo.stage_netflix
CROSS APPLY string_split(listed_in,',')
WHERE listed_in IS NOT NULL AND
	  TRIM(value) <> ''
GROUP BY TRIM(value)
ORDER BY Number DESC;


-------Content analysis across 4 platforms--------
SELECT  'Netflix' AS Platform,
	     type,
		 COUNT(*) AS Total
FROM dbo.stage_netflix
GROUP BY type

UNION ALL

SELECT 'Amazon Prime',
	    type,
		COUNT(*) AS Total
FROM dbo.stage_amazon_prime
GROUP BY type

UNION ALL

SELECT 'Hotstar',
	    type,
		COUNT(*) AS Total
FROM dbo.stage_hotstar
GROUP BY type

UNION ALL

SELECT 'Hulu',
	    type,
		COUNT(*) AS Total
FROM dbo.stage_hulu
GROUP BY type;


--------Overall content across 4 platforms----------
SELECT  'Netflix' AS Platform,
		 COUNT(title) AS Total
FROM dbo.stage_netflix

UNION ALL

SELECT 'Amazon Prime',
		COUNT(title) AS Total
FROM dbo.stage_amazon_prime

UNION ALL

SELECT 'Hotstar',
		COUNT(title) AS Total
FROM dbo.stage_hotstar

UNION ALL

SELECT 'Hulu',
		COUNT(title) AS Total
FROM dbo.stage_hulu

ORDER BY Total DESC;


-------% contribution across 4 platforms (using CTE)------
WITH Platform_count as
		(
		  SELECT 'Netflix' As Platform,
		  COUNT(*) AS [Total count]
		  FROM dbo.stage_netflix

		  UNION ALL

		  SELECT 'Amazon Prime',
		  COUNT(*)
		  FROM dbo.stage_amazon_prime

		  UNION ALL

		  SELECT 'Hotstar',
		  COUNT(*)
		  FROM dbo.stage_hotstar

		  UNION ALL

		  SELECT 'Hulu',
		  COUNT(*)
		  FROM dbo.stage_hulu
		)
SELECT Platform,
	   [Total count],
	   CAST(
		    [Total count]*100.0/SUM([Total count]) OVER()
		    AS DECIMAL(10,2)
	       ) AS [Contribution %]
FROM Platform_count;


-------------titles in more than one platform-------
WITH OTT_Combined AS
(
    SELECT title, 'Netflix' AS Platform
    FROM dbo.stage_netflix

    UNION ALL

    SELECT title, 'Amazon Prime'
    FROM dbo.stage_amazon_prime

    UNION ALL

    SELECT title, 'Hotstar'
    FROM dbo.stage_hotstar

    UNION ALL

    SELECT title, 'Hulu'
    FROM dbo.stage_hulu
)
SELECT title,COUNT(DISTINCT Platform) AS [Platform count]
FROM OTT_Combined
GROUP BY title
HAVING COUNT(DISTINCT Platform)>1
ORDER BY [Platform count] DESC;


-------------titles exactly in one platform-------
WITH OTT_Combined AS
(
    SELECT title, 'Netflix' AS Platform
    FROM dbo.stage_netflix

    UNION ALL

    SELECT title, 'Amazon Prime'
    FROM dbo.stage_amazon_prime

    UNION ALL

    SELECT title, 'Hotstar'
    FROM dbo.stage_hotstar

    UNION ALL

    SELECT title, 'Hulu'
    FROM dbo.stage_hulu
),
Title_Platform_count AS(
                         SELECT title,COUNT(DISTINCT Platform) AS [Platform count]
                         FROM OTT_Combined
                         GROUP BY title
						 )
SELECT c.title,c.Platform,t.[Platform count]
FROM OTT_Combined AS c
INNER JOIN Title_Platform_count AS t
	ON c.title=t.title
WHERE t.[Platform count]=1;
