----Title analysis
----titles available on two or more OTT platform------
SELECT UPPER(TRIM(Title)) AS [Standardized Title],
	   COUNT(DISTINCT Platform) AS [Platform count]
FROM dbo.vw_OTT_Cleaned
GROUP BY UPPER(TRIM(Title))
HAVING COUNT(DISTINCT Platform)>1
ORDER BY [Platform count] DESC;


------titles available exclusively on each OTT platform-----
SELECT UPPER(TRIM(Title)) AS [Standardized Title],
	   MAX(Platform) AS [Exclusive Platform],
	   COUNT(DISTINCT Platform) AS [Platform count]
FROM dbo.vw_OTT_Cleaned
GROUP BY UPPER(TRIM(Title))
HAVING COUNT(DISTINCT Platform)=1
ORDER BY [Exclusive Platform],[Platform count];


-----number of exclusive titles on each OTT platform-----
WITH Exclusive_Titles AS
(
	SELECT UPPER(TRIM(Title)) AS [Standardized Title],
		   MAX(Platform) AS [Exclusive Platform]
	FROM dbo.vw_OTT_Cleaned
	GROUP BY UPPER(TRIM(Title))
	HAVING COUNT(DISTINCT Platform)=1
)
SELECT [Exclusive Platform],COUNT(*) AS [Exclusive Title count]
FROM Exclusive_Titles
GROUP BY [Exclusive Platform]
ORDER BY [Exclusive Title count] DESC;


----platform with highest percentage of exclusive titles compared with its total catalogue------

WITH Exclusive_Titles AS
(
    SELECT
        UPPER(TRIM(Title)) AS [Standardized Title],
        MAX(Platform) AS [Exclusive Platform]
    FROM dbo.vw_OTT_Cleaned
    GROUP BY UPPER(TRIM(Title))
    HAVING COUNT(DISTINCT Platform) = 1
),

Exclusive_Count AS
(
    SELECT
        [Exclusive Platform] AS Platform,
        COUNT(*) AS [Exclusive Title Count]
    FROM Exclusive_Titles
    GROUP BY [Exclusive Platform]
),

Platform_Catalogue AS
(
    SELECT
        Platform,
        COUNT(DISTINCT UPPER(TRIM(Title))) AS [Total Titles]
    FROM dbo.vw_OTT_Cleaned
    GROUP BY Platform
)

SELECT
    P.Platform,
    P.[Total Titles],
    COALESCE(E.[Exclusive Title Count], 0) AS [Exclusive Title Count],

    CAST(
        COALESCE(E.[Exclusive Title Count], 0) * 100.0
        / NULLIF(P.[Total Titles], 0)
        AS DECIMAL(10,2)
    ) AS [Exclusive Content Percentage]

FROM Platform_Catalogue P
LEFT JOIN Exclusive_Count E
    ON P.Platform = E.Platform

ORDER BY [Exclusive Content Percentage] DESC;



-----how many titles are shared across exactly 2, 3, or 4 OTT platforms------
WITH Title_Platform_Count AS
(
    SELECT
        UPPER(TRIM(Title)) AS Standardized_Title,
        COUNT(DISTINCT Platform) AS Platform_Count
    FROM dbo.vw_OTT_Cleaned
    GROUP BY UPPER(TRIM(Title))
    HAVING COUNT(DISTINCT Platform) > 1
)

SELECT
    Platform_Count,
    COUNT(*) AS Shared_Title_Count
FROM Title_Platform_Count
GROUP BY Platform_Count
ORDER BY Platform_Count;

-----Genre analysis-----
----total number of titles under each genre for each platform-----
WITH Genre_Cleaning AS
(
    SELECT
        Content_ID,
        Platform,
        REPLACE(
            Genre,
            'Arts, Entertainment, and Culture',
            'Arts|Entertainment|and Culture'
        ) AS Corrected_Genre
    FROM dbo.vw_OTT_Cleaned
),
Genre_Split AS
(
    SELECT
        Content_ID,
        Platform,
        TRIM(
            REPLACE(value, '|', ',')
        ) AS Genre
    FROM Genre_Cleaning
    CROSS APPLY STRING_SPLIT(Corrected_Genre, ',')
)
SELECT
    Platform,
    Genre,
    COUNT(DISTINCT Content_ID) AS Unique_Titles
FROM Genre_Split
GROUP BY Platform, Genre
ORDER BY Platform, Unique_Titles DESC;


-----Top 5 genres for each OTT platform----
WITH Genre_Cleaning AS
(
    SELECT
        Content_ID,
        Platform,
        REPLACE(
            Genre,
            'Arts, Entertainment, and Culture',
            'Arts|Entertainment|and Culture'
        ) AS Corrected_Genre
    FROM dbo.vw_OTT_Cleaned
),
Genre_Split AS
(
    SELECT
        Content_ID,
        Platform,
        TRIM(REPLACE(value, '|', ',')) AS Genre
    FROM Genre_Cleaning
    CROSS APPLY STRING_SPLIT(Corrected_Genre, ',')
),
Genre_Count AS
(
    SELECT
        Platform,
        Genre,
        COUNT(DISTINCT Content_ID) AS Unique_Titles
    FROM Genre_Split
    GROUP BY Platform, Genre
),
Genre_Ranking AS
(
    SELECT
        Platform,
        Genre,
        Unique_Titles,
        ROW_NUMBER() OVER
        (
            PARTITION BY Platform
            ORDER BY Unique_Titles DESC
        ) AS Genre_Rank
    FROM Genre_Count
)
SELECT
    Platform,
    Genre,
    Unique_Titles,
    Genre_Rank
FROM Genre_Ranking
WHERE Genre_Rank <= 5
ORDER BY Platform, Genre_Rank;

----Content type analysis----
----number of Movies and TV Shows on each OTT platform----
SELECT
    Platform,
    Content_Type,
    COUNT(*) AS Total_Content
FROM dbo.vw_OTT_Cleaned
GROUP BY Platform,Content_Type
ORDER BY Platform,Total_Content DESC;


---percentage contribution of Movies and TV Shows within each platform---
WITH Content_Count AS
(
    SELECT
        Platform,
        Content_Type,
        COUNT(*) AS Total_Content
    FROM dbo.vw_OTT_Cleaned
    GROUP BY Platform, Content_Type
)
SELECT
    Platform,
    Content_Type,
    Total_Content,
    CONCAT(
     CAST(
        Total_Content * 100.0 /
        SUM(Total_Content) OVER (PARTITION BY Platform)
        AS DECIMAL(10,2)
      ),'%')
      AS Content_Percentage
FROM Content_Count
ORDER BY Platform, Total_Content DESC;


----Release-year analysis----
---total number of titles released in each year for each platform---
SELECT Platform,
       Release_Year,
       COUNT(*) AS Total_count
FROM dbo.vw_OTT_Cleaned
GROUP BY Platform,Release_Year
ORDER BY Platform,Release_Year DESC;


----top 5 release years per platform----
WITH Release_Year_Count AS
(
    SELECT
        Platform,
        Release_Year,
        COUNT(*) AS Total_Count
    FROM dbo.vw_OTT_Cleaned
    GROUP BY
        Platform,
        Release_Year
),
Release_Year_Ranking AS
(
    SELECT
        Platform,
        Release_Year,
        Total_Count,
        ROW_NUMBER() OVER
        (
            PARTITION BY Platform
            ORDER BY Total_Count DESC
        ) AS Year_Rank
    FROM Release_Year_Count
)
SELECT
    Platform,
    Release_Year,
    Total_Count,
    Year_Rank
FROM Release_Year_Ranking
WHERE Year_Rank <= 5
ORDER BY Platform, Year_Rank;


----Release-year trends across OTT platforms----
SELECT
    Platform,
    CASE
        WHEN Release_Year < 2000 THEN 'Before 2000'
        WHEN Release_Year BETWEEN 2000 AND 2015 THEN '2000-2015'
        ELSE '2016-2021'
    END AS Release_Period,
    COUNT(*) AS Total_Content
FROM dbo.vw_OTT_Cleaned
GROUP BY
    Platform,
    CASE
        WHEN Release_Year < 2000 THEN 'Before 2000'
        WHEN Release_Year BETWEEN 2000 AND 2015 THEN '2000-2015'
        ELSE '2016-2021'
    END
ORDER BY Platform, Release_Period;


-----release-period percentages----
WITH Release_Period AS
(
    SELECT
        Platform,
        CASE
            WHEN Release_Year < 2000 THEN 'Before 2000'
            WHEN Release_Year BETWEEN 2000 AND 2015 THEN '2000-2015'
            ELSE '2016-2021'
        END AS Release_Period,
        COUNT(*) AS Total_Content
    FROM dbo.vw_OTT_Cleaned
    GROUP BY
        Platform,
        CASE
            WHEN Release_Year < 2000 THEN 'Before 2000'
            WHEN Release_Year BETWEEN 2000 AND 2015 THEN '2000-2015'
            ELSE '2016-2021'
        END
)
SELECT
    Platform,
    Release_Period,
    Total_Content,
    CAST(
        Total_Content * 100.0 /
        SUM(Total_Content) OVER (PARTITION BY Platform)
        AS DECIMAL(10,2)
    ) AS Content_Percentage
FROM Release_Period
ORDER BY Platform, Release_Period;


----Age-rating analysis---
----Top 5 age ratings for each OTT platform----
WITH Rating_Count AS
(
    SELECT
        Platform,
        Age_Rating,
        COUNT(*) AS Total_Content
    FROM dbo.vw_OTT_Cleaned
    WHERE Age_Rating IS NOT NULL
    GROUP BY Platform, Age_Rating
),
Rating_Ranking AS
(
    SELECT
        Platform,
        Age_Rating,
        Total_Content,
        ROW_NUMBER() OVER
        (
            PARTITION BY Platform
            ORDER BY Total_Content DESC
        ) AS Rating_Rank
    FROM Rating_Count
)
SELECT
    Platform,
    Age_Rating,
    Total_Content,
    Rating_Rank
FROM Rating_Ranking
WHERE Rating_Rank <= 5
ORDER BY Platform, Rating_Rank;


-----Duration analysis-----
-----movie duration----
SELECT
    Platform,
    COUNT(Duration_minutes) AS Movies_With_Duration,
    CAST(
        AVG(CAST(Duration_minutes AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS Avg_Movie_Minutes,
    MIN(Duration_minutes) AS Min_Movie_Minutes,
    MAX(Duration_minutes) AS Max_Movie_Minutes
FROM dbo.vw_OTT_Cleaned
WHERE Content_Type = 'Movie'
GROUP BY Platform
ORDER BY Avg_Movie_Minutes DESC;


--------TV Shows duration----
SELECT
    Platform,
    COUNT(Duration_seasons) AS Shows_With_Duration,
    CAST(
        AVG(CAST(Duration_seasons AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS Avg_Seasons,
    MIN(Duration_seasons) AS Min_Seasons,
    MAX(Duration_seasons) AS Max_Seasons
FROM dbo.vw_OTT_Cleaned
WHERE Content_Type = 'TV Show'
GROUP BY Platform
ORDER BY Avg_Seasons DESC;


-----Final validation----
SELECT
    Platform,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Content_ID) AS Unique_Content_IDs,
    COUNT(DISTINCT UPPER(TRIM(Title))) AS Unique_Titles,
    SUM(CASE WHEN Content_Type = 'Movie' THEN 1 ELSE 0 END) AS Movies,
    SUM(CASE WHEN Content_Type = 'TV Show' THEN 1 ELSE 0 END) AS TV_Shows
FROM dbo.vw_OTT_Cleaned
GROUP BY Platform
ORDER BY Platform;


SELECT * FROM dbo.vw_OTT_Cleaned;

SELECT COUNT(*) AS Total
FROM dbo.vw_OTT_Cleaned;










