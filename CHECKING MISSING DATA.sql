------CHECK FOR MISSING VALUES-----
SELECT Platform,
	   COUNT(*) AS Total,
	   SUM(CASE WHEN Title IS NULL THEN 1 ELSE 0 END) AS [Missing title],
	   SUM(CASE WHEN Director IS NULL THEN 1 ELSE 0 END) AS [Missing director],
	   SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS [Missing Country],
	   SUM(CASE WHEN Date_Added IS NULL THEN 1 ELSE 0 END) AS [Missing date],
	   SUM(CASE WHEN Genre IS NULL THEN 1 ELSE 0 END) AS [Genre]
FROM dbo.vw_ott_combined
GROUP BY Platform;

-----CHECK BLANKS FOR Title-----
SELECT Platform,
	   COUNT(*) AS [Blank title count]
FROM dbo.vw_ott_combined
WHERE Title IS NULL OR TRIM(Title)=''
GROUP BY Platform;


-----CHECKING NO OF MISSING VALUES & BLANKS ACROSS ALL PLATFORM COLUMNS-----
SELECT Platform,
	   COUNT(*) AS [Total records],
	   SUM(CASE WHEN Content_ID IS NULL OR TRIM(Content_ID)='' THEN 1 ELSE 0 END) AS [Missing or blank ID],
	   SUM(CASE WHEN Platform IS NULL OR TRIM(Platform)='' THEN 1 ELSE 0 END) AS [Missing or blank platform],
	   SUM(CASE WHEN Content_Type IS NULL OR TRIM(Content_Type)='' THEN 1 ELSE 0 END) AS [Missing or blank type],
	   SUM(CASE WHEN Title IS NULL OR TRIM(Title)='' THEN 1 ELSE 0 END) AS [Missing or blank titles],
	   SUM(CASE WHEN Director IS NULL OR TRIM(Director)='' THEN 1 ELSE 0 END) AS [Missing or blank director],
	   SUM(CASE WHEN [Cast] IS NULL OR TRIM([Cast])='' THEN 1 ELSE 0 END) AS [Missing or blank cast],
	   SUM(CASE WHEN Country IS NULL OR TRIM(Country)='' THEN 1 ELSE 0 END) AS [Missing or blank country],
	   SUM(CASE WHEN Date_Added IS NULL OR TRIM(Date_Added)='' THEN 1 ELSE 0 END) AS [Missing or blank date],
	   SUM(CASE WHEN Release_Year IS NULL OR TRIM(Release_Year)='' THEN 1 ELSE 0 END) AS [Missing or blank year],
	   SUM(CASE WHEN Age_Rating IS NULL OR TRIM(Age_Rating)='' THEN 1 ELSE 0 END) AS [Missing or blank age rating],
	   SUM(CASE WHEN Duration IS NULL OR TRIM(Duration)='' THEN 1 ELSE 0 END) AS [Missing or blank duration],
	   SUM(CASE WHEN Genre IS NULL OR TRIM(Genre)='' THEN 1 ELSE 0 END) AS [Missing or blank genre],
	   SUM(CASE WHEN [Description] IS NULL OR TRIM([Description])='' THEN 1 ELSE 0 END) AS [Missing or blank description]
FROM dbo.vw_ott_combined
GROUP BY Platform;


-------CHECKING FOR DUPLICATE IDs---------
SELECT Platform,Content_ID,
	   COUNT(*) AS [Total records]
FROM dbo.vw_ott_combined
GROUP BY Platform,Content_ID
HAVING COUNT(*) >1;


------DATE VALIDATION-counting invalid dates---------
SELECT Platform,
	   COUNT(*) AS Invalid_date_count
FROM dbo.vw_ott_combined
WHERE Date_Added IS NOT NULL 
	AND TRY_CONVERT(date,Date_Added) IS NULL
GROUP BY Platform;


------COUNT OF VALID DATES-----
SELECT Platform,COUNT(*) AS valid_date_count
FROM dbo.vw_ott_combined
WHERE TRY_CONVERT(date,Date_Added) IS NOT NULL
GROUP BY Platform;

-----COUNT OF INVALID YEAR-------
SELECT Platform,COUNT(*) AS Invalid_yr_count
FROM dbo.vw_ott_combined
WHERE Release_Year IS NOT NULL
	AND TRY_CONVERT(int,Release_Year) IS NULL
GROUP BY Platform;


-----CHECK CONTENT TYPE VALUES----
SELECT Platform,
	   Content_Type,
       COUNT(*) AS Total
FROM dbo.vw_ott_combined
GROUP BY Platform, Content_Type
ORDER BY Platform, Content_Type;


-------CHECK DURATION VALUES------
SELECT Platform,Content_Type,Duration,
	   COUNT(*) AS Total
FROM dbo.vw_ott_combined
GROUP BY Platform,Content_Type,Duration;


------VALIDATING DURATION------
SELECT Platform,
	   Content_ID,
	   Title,
	   Duration,
	   TRY_CONVERT(int,REPLACE(Duration,' min','')) AS Duration_minutes
FROM dbo.vw_ott_combined
WHERE Content_Type='Movie'
	AND (
		TRY_CONVERT(int,REPLACE(Duration,' min',''))=0
		OR TRY_CONVERT(int,REPLACE(Duration,' min',''))>300
		)
ORDER BY Duration_minutes DESC;	  


-----DISTINCT AGE RATING VALUES---
SELECT Platform,Age_Rating,COUNT(*) AS Total
FROM dbo.vw_ott_combined
GROUP BY Platform,Age_Rating
ORDER BY Platform,Age_Rating;


------CHECKING INVALID VALUES OF RATING ACROSS HULU----
SELECT
    Platform,
    Content_ID,
    Title,
    Content_Type,
    Age_Rating,
    Duration
FROM dbo.vw_OTT_Combined
WHERE Platform = 'Hulu'
  AND (
       Age_Rating LIKE '%min%'
       OR Age_Rating LIKE '%Season%'
  );


-------CHECKING INCORRECT CONTENT TYPE COUNT-----
SELECT
    Platform,
    Content_Type,
    COUNT(*) AS Incorrect_Type_Count
FROM dbo.vw_OTT_Combined
WHERE Platform = 'Hulu'
  AND Content_Type = 'Movie'
  AND Age_Rating LIKE '%Season%'
GROUP BY Platform, Content_Type;


------VERIFYING BETWEEN TYPE & RATING------
SELECT
    Content_ID,
    Title,
    Content_Type,
    Age_Rating,
    Duration
FROM dbo.vw_OTT_Combined
WHERE Platform = 'Hulu'
  AND Content_Type = 'Movie'
  AND Age_Rating LIKE '%Season%'
ORDER BY Title;


------COUNT OF INCORRECT RATING VALUE AS MINUTES-----
SELECT COUNT(*) AS Hulu_movie_min_records
FROM dbo.vw_ott_combined
WHERE Platform='Hulu'
	AND Content_Type='Movie'
	AND Age_Rating LIKE '%min';


--------CHECKING NETFLIX FOR INCORRECT RATING VALUES----
SELECT
    Content_ID,
    Title,
    Content_Type,
    Age_Rating,
    Duration
FROM dbo.vw_OTT_Combined
WHERE Platform = 'Netflix'
  AND Age_Rating LIKE '%min%';



SELECT
    Platform,
    COUNT(*) AS Records_With_Both_Values
FROM dbo.vw_OTT_Combined
WHERE (
        Age_Rating LIKE '%min%'
        OR Age_Rating LIKE '%Season%'
      )
  AND Duration IS NOT NULL
GROUP BY Platform;


------CLEANING TITLES-----
SELECT Platform,Title,TRIM(Title) AS Cleaned_title
FROM dbo.vw_ott_combined
WHERE Title <> TRIM(Title)
ORDER BY Platform,Title;


-------DUPLICATE TITLES CHECK----
SELECT
    Platform,
    Title,
    COUNT(*) AS Duplicate_Count
FROM dbo.vw_ott_combined
GROUP BY Platform, Title
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;


-----IDENTIFY DUPLICATE TITLE RECORDS----
WITH Dup_titles AS(
			SELECT Platform,Title
			FROM dbo.vw_ott_combined
			GROUP BY Platform,Title
			HAVING COUNT(*)>1
			)
SELECT c.Platform,
	   c.Content_ID,
	   c.Content_Type,
	   c.Title,
	   c.Release_Year,
	   c.Duration
FROM dbo.vw_ott_combined AS c
INNER JOIN Dup_titles AS d
	ON c.Platform=d.Platform
	AND c.Title=d.Title
ORDER BY c.Platform,c.Title;


-------IDENTIFY CASE INSENSITIVE DUP TITLES----
SELECT
    Platform,
    UPPER(TRIM(Title)) AS Standardized_Title,
    COUNT(*) AS Total_Records
FROM dbo.vw_ott_combined
GROUP BY
    Platform,
    UPPER(TRIM(Title))
HAVING COUNT(*) > 1
ORDER BY Platform, Total_Records DESC;


------IDENTIFY DIRECTOR & CAST WHITESPACE----
SELECT Platform,
	   COUNT(
	   CASE WHEN Director IS NOT NULL 
	   AND Director <> TRIM(Director) THEN 1 
	   END
	   ) AS Director_space_count,
	   COUNT(
	   CASE WHEN [Cast] IS NOT NULL
	   AND [CAST] <> TRIM([Cast]) THEN 1
	   END
	   ) AS Cast_space_count
FROM dbo.vw_ott_combined
GROUP BY Platform
ORDER BY Platform;


-----CHECKING TOP 20 DIRECTOR & CAST WHITESPACES---
SELECT TOP 20
    Platform,
    Content_ID,
    '[' + Director + ']' AS Director_Check,
    '[' + [Cast] + ']' AS Cast_Check
FROM dbo.vw_ott_combined
WHERE
    (Director IS NOT NULL AND Director <> TRIM(Director))
    OR
    ([Cast] IS NOT NULL AND [Cast] <> TRIM([Cast]));


-------CHECKING WHITESPACE WITH COUNTRY AND GENRE------
SELECT Platform,
	   COUNT(
			 CASE WHEN Country IS NOT NULL
			 AND Country <> TRIM(Country)
			 THEN 1
			 END
			) AS Country_space_count,
		COUNT(
			  CASE WHEN Genre IS NOT NULL
			  AND Genre <> TRIM(Genre)
			  THEN 1
			  END
			  ) AS Genre_space_count
FROM dbo.vw_ott_combined
GROUP BY Platform
ORDER BY Platform;


-----SPLITTING MULTIVALUES IN GENRE COLUMN---
SELECT
    c.Platform,
    COUNT(*) AS Total_Genre_Values,
    COUNT(
		CASE
        WHEN s.value <> TRIM(s.value)
        THEN 1
		END) AS Genre_Space_Count
FROM dbo.vw_ott_combined c
CROSS APPLY STRING_SPLIT(c.Genre, ',') s
GROUP BY c.Platform
ORDER BY c.Platform;


--------GENRE CHECK------
SELECT TOP 15
    c.Platform,
    c.Title,
    '[' + s.value + ']' AS Genre_Check,
    '[' + TRIM(s.value) + ']' AS Cleaned_Genre
FROM dbo.vw_ott_combined c
CROSS APPLY STRING_SPLIT(c.Genre, ',') s
WHERE s.value <> TRIM(s.value)
ORDER BY c.Platform, c.Title;



-----CHECK FOR SUSPICIOUS YEAR COUNT----
SELECT
    Platform,
    MIN(TRY_CONVERT(INT, Release_Year)) AS Min_Release_Year,
    MAX(TRY_CONVERT(INT, Release_Year)) AS Max_Release_Year,
    COUNT(
		  CASE
          WHEN TRY_CONVERT(INT, Release_Year) < 1888
          OR TRY_CONVERT(INT, Release_Year) > 2026
          THEN 1
		  END) AS Suspicious_Year_Count
FROM dbo.vw_ott_combined
GROUP BY Platform
ORDER BY Platform;





	  

