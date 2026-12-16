CREATE OR ALTER VIEW dbo.vw_OTT_Cleaned
AS

WITH Corrected_data AS
(
	SELECT Content_ID,
		   Platform,
		   --correct Hulu content type----
		   CASE 
			WHEN Platform='Hulu'
			     AND Content_Type='Movie'
				 AND Age_Rating LIKE '%Season%'
			THEN 'TV Show' ELSE Content_Type
		   END AS Content_Type,

		   NULLIF(TRIM(Title),'') AS Title,
		   NULLIF(TRIM(Director),'') AS Director,
		   NULLIF(TRIM([Cast]),'')AS [Cast],
		   NULLIF(TRIM(Country),'') AS Country,

		   ----correct data type----
		   TRY_CONVERT(date,Date_Added) AS Date_Added,
		   TRY_CONVERT(int,Release_Year)AS Release_Year,

		   --Remove misplaced duration values from Age_Rating---
		   CASE
			WHEN Age_Rating LIKE '%min%'
			  OR Age_Rating LIKE '%Season%'
			THEN NULL
			ELSE NULLIF(TRIM(Age_Rating),'')
		   END AS Age_Rating,

		   --Move misplaced duration values into Duration--
		   CASE
		    WHEN Age_Rating LIKE '%min%'
			  OR Age_Rating LIKE '%Season%'
			THEN TRIM(Age_Rating)


			--Convert zero-minute movie durations to NULL--
			WHEN Content_Type='Movie'
				AND TRY_CONVERT(int,REPLACE(TRIM(Duration),' min',''))=0
			THEN NULL
			ELSE NULLIF(TRIM(Duration),'')
		  END AS Duration,

		  NULLIF(TRIM(Genre),'') AS Genre,
		  NULLIF(TRIM([Description]),'') AS [Description]


	FROM dbo.vw_ott_combined
)

SELECT
    Content_ID,
    Platform,
    Content_Type,
    Title,
    Director,
    [Cast],
    Country,
    Date_Added,
    Release_Year,
    Age_Rating,
    Duration,
    Genre,
    [Description],

	---numeric movie duration--
	CASE
		WHEN Content_Type='Movie'
		THEN TRY_CONVERT(int,REPLACE(Duration,' min',''))
	END AS Duration_minutes,

	--numeric TV Show duration--
	CASE
		WHEN Content_Type='TV Show'
		THEN TRY_CONVERT(int,TRIM(REPLACE(REPLACE(Duration,' Seasons',''),' Season','')))
	END AS Duration_seasons

FROM Corrected_data;


------VALIDATION----
SELECT
    Platform,
    Content_Type,
    COUNT(*) AS Total_Records
FROM dbo.vw_OTT_Cleaned
GROUP BY Platform, Content_Type
ORDER BY Platform, Content_Type;

----TOTAL RECORDS---
SELECT COUNT(*) AS [Total records]
FROM dbo.vw_OTT_Cleaned;


-----Hulu OTT--
SELECT
    Platform,
    Content_Type,
    COUNT(*) AS Total_Records
FROM dbo.vw_OTT_Cleaned
WHERE Platform = 'Hulu'
GROUP BY Platform, Content_Type;


----CHECKING NUMERIC DURATION MINUTES & SEASONS---
SELECT
    Platform,
    Content_Type,
    COUNT(*) AS Total_Records,
    COUNT(Duration_Minutes) AS Records_With_Minutes,
    COUNT(Duration_Seasons) AS Records_With_Seasons
FROM dbo.vw_OTT_Cleaned
GROUP BY Platform, Content_Type
ORDER BY Platform, Content_Type;


----CHECK IF AGE RATING COLUMN DOESNT CONTAIN MINUTES OR SEASONS---
SELECT
    Platform,
    COUNT(*) AS Incorrect_Age_Rating_Count
FROM dbo.vw_OTT_Cleaned
WHERE Age_Rating LIKE '%min%'
   OR Age_Rating LIKE '%Season%'
GROUP BY Platform;



------COMPARING OLD & NEW DATASET RECORD-COUNT----
SELECT
    'Combined View' AS Dataset,
     COUNT(*) AS Total_Records
FROM dbo.vw_ott_combined

UNION ALL

SELECT
    'Cleaned View',
     COUNT(*)
FROM dbo.vw_OTT_Cleaned;



					
