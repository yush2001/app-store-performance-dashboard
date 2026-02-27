-- ============================================================
-- App Store Performance Analysis
-- Dataset: Apple AppStore Apps — 1.2M+ records (gauthamp10, Kaggle)
-- Collected: October 2021 | Apps from 2008–2021
-- Table: appleAppData
-- Author: [Your Name]
-- ============================================================
-- COLUMNS:
--   App_Id, App_Name, Appstore_URL, Primary_Genre, Content_Rating,
--   Size_Bytes, Required_IOS_Version, Released, Updated, Version,
--   Price, Currency, Free, DeveloperId, Developer, Developer_Url,
--   Average_User_Rating, Reviews, Current_Version_Score,
--   Current_Version_Reviews
-- ============================================================


-- ============================================================
-- SECTION 0: DATA EXPLORATION & QUALITY CHECKS
-- ============================================================

-- Total record count (should be 1.2M+)
SELECT COUNT(*) AS total_apps FROM appleAppData;

-- Snapshot of data shape
SELECT
    COUNT(*)                                                        AS total_apps,
    COUNT(DISTINCT Primary_Genre)                                   AS unique_genres,
    COUNT(DISTINCT DeveloperId)                                     AS unique_developers,
    SUM(CASE WHEN Free = 1  THEN 1 ELSE 0 END)                AS free_apps,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)                AS paid_apps,
    ROUND(MIN(CAST(Price AS FLOAT)), 2)                             AS min_price,
    ROUND(MAX(CAST(Price AS FLOAT)), 2)                             AS max_price
FROM appleAppData;

-- Check for nulls across key columns
SELECT
    SUM(CASE WHEN App_Name          IS NULL OR App_Name     = '' THEN 1 ELSE 0 END) AS missing_name,
    SUM(CASE WHEN Primary_Genre     IS NULL OR Primary_Genre= '' THEN 1 ELSE 0 END) AS missing_genre,
    SUM(CASE WHEN Price             IS NULL                      THEN 1 ELSE 0 END) AS missing_price,
    SUM(CASE WHEN Free              IS NULL                      THEN 1 ELSE 0 END) AS missing_free_flag,
    SUM(CASE WHEN Released          IS NULL                      THEN 1 ELSE 0 END) AS missing_release_date,
    SUM(CASE WHEN Average_User_Rating IS NULL                    THEN 1 ELSE 0 END) AS missing_avg_rating
FROM appleAppData;

-- Duplicate App_Id check
SELECT App_Id, COUNT(*) AS cnt
FROM appleAppData
GROUP BY App_Id
HAVING COUNT(*) > 1
ORDER BY cnt DESC
LIMIT 20;

-- Price tier distribution with window-based percentage
SELECT
    CASE
        WHEN Free = 1                                                      THEN 'Free'
        WHEN CAST(Price AS FLOAT) < 1.00                       THEN '$0.01–$0.99'
        WHEN CAST(Price AS FLOAT) BETWEEN 1.00 AND 2.99        THEN '$1.00–$2.99'
        WHEN CAST(Price AS FLOAT) BETWEEN 3.00 AND 9.99        THEN '$3.00–$9.99'
        ELSE '$10.00+'
    END                                                                         AS price_tier,
    COUNT(*)                                                                    AS app_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)                         AS pct_of_total
FROM appleAppData
GROUP BY price_tier
ORDER BY MIN(CAST(Price AS FLOAT));


-- ============================================================
-- SECTION 1: PRICING STRATEGY — FREE VS. PAID
-- ============================================================

-- Core free vs. paid comparison
SELECT
    CASE WHEN Free = 1 THEN 'Free' ELSE 'Paid' END            AS app_type,
    COUNT(*)                                                        AS app_count,
    ROUND(AVG(Average_User_Rating), 2)                              AS avg_rating,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                           AS avg_reviews,
    ROUND(AVG(CAST(Size_Bytes AS FLOAT)) / 1048576.0, 1)           AS avg_size_mb
FROM appleAppData
WHERE Average_User_Rating IS NOT NULL
GROUP BY app_type;

-- Price tier breakdown within paid apps
SELECT
    CASE
        WHEN CAST(Price AS FLOAT) < 1.00                   THEN '$0.01–$0.99'
        WHEN CAST(Price AS FLOAT) BETWEEN 1.00 AND 2.99   THEN '$1.00–$2.99'
        WHEN CAST(Price AS FLOAT) BETWEEN 3.00 AND 9.99   THEN '$3.00–$9.99'
        ELSE '$10.00+'
    END                                                                     AS price_tier,
    COUNT(*)                                                                AS app_count,
    ROUND(AVG(Average_User_Rating), 2)                                      AS avg_rating,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                                   AS avg_reviews,
    ROUND(AVG(CAST(Price AS FLOAT)), 2)                    AS avg_price
FROM appleAppData
WHERE Free = 0
  AND Average_User_Rating IS NOT NULL
GROUP BY price_tier
ORDER BY MIN(CAST(Price AS FLOAT));

-- Top 15 paid apps by review count (highest-engagement paid apps)
SELECT
    App_Name,
    Primary_Genre,
    Price,
    Average_User_Rating,
    Reviews,
    Developer
FROM appleAppData
WHERE Free = 0
  AND Average_User_Rating IS NOT NULL
ORDER BY CAST(Reviews AS INT) DESC
LIMIT 15;


-- ============================================================
-- SECTION 2: ENGAGEMENT & RATINGS DRIVERS
-- ============================================================

-- App size vs. ratings: does feature richness (size) drive higher scores?
SELECT
    CASE
        WHEN CAST(Size_Bytes AS FLOAT) / 1048576 < 50   THEN '< 50 MB'
        WHEN CAST(Size_Bytes AS FLOAT) / 1048576 < 200  THEN '50–199 MB'
        WHEN CAST(Size_Bytes AS FLOAT) / 1048576 < 500  THEN '200–499 MB'
        ELSE '500 MB+'
    END                                                  AS size_bucket,
    COUNT(*)                                             AS app_count,
    ROUND(AVG(Average_User_Rating), 2)                   AS avg_rating,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                AS avg_reviews
FROM appleAppData
WHERE Average_User_Rating IS NOT NULL
  AND Size_Bytes IS NOT NULL
GROUP BY size_bucket
ORDER BY MIN(CAST(Size_Bytes AS FLOAT));

-- Content rating vs. avg user rating (audience targeting signal)
SELECT
    Content_Rating,
    COUNT(*)                                             AS app_count,
    ROUND(AVG(Average_User_Rating), 2)                   AS avg_rating,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                AS avg_reviews,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)      AS paid_apps
FROM appleAppData
WHERE Average_User_Rating IS NOT NULL
  AND Content_Rating IS NOT NULL
GROUP BY Content_Rating
ORDER BY avg_rating DESC;

-- Update recency vs. ratings: recently-maintained apps rate higher?
SELECT
    CASE
        WHEN CAST(STRFTIME('%Y', Updated) AS INT) >= 2021  THEN '2021 (recent)'
        WHEN CAST(STRFTIME('%Y', Updated) AS INT) = 2020   THEN '2020'
        WHEN CAST(STRFTIME('%Y', Updated) AS INT) = 2019   THEN '2019'
        WHEN CAST(STRFTIME('%Y', Updated) AS INT) = 2018   THEN '2018'
        ELSE 'Before 2018 (stale)'
    END                                                    AS last_updated_year,
    COUNT(*)                                               AS app_count,
    ROUND(AVG(Average_User_Rating), 2)                     AS avg_rating,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                  AS avg_reviews
FROM appleAppData
WHERE Average_User_Rating IS NOT NULL
  AND Updated IS NOT NULL
GROUP BY last_updated_year
ORDER BY MIN(Updated) DESC;

-- Rating consistency: current version score vs. all-time average
-- Large deltas signal recent quality regression or improvement
SELECT
    App_Name,
    Primary_Genre,
    Price,
    Average_User_Rating                                    AS alltime_rating,
    Current_Version_Score                                  AS current_rating,
    ROUND(Current_Version_Score - Average_User_Rating, 2)  AS rating_delta,
    Reviews
FROM appleAppData
WHERE Average_User_Rating IS NOT NULL
  AND Current_Version_Score IS NOT NULL
  AND CAST(Reviews AS INT) > 1000
ORDER BY ABS(Current_Version_Score - Average_User_Rating) DESC
LIMIT 25;


-- ============================================================
-- SECTION 3: GENRE / CATEGORY PERFORMANCE
-- ============================================================

-- Full genre scorecard
SELECT
    Primary_Genre,
    COUNT(*)                                                        AS total_apps,
    SUM(CASE WHEN Free = 1  THEN 1 ELSE 0 END)                AS free_apps,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)                AS paid_apps,
    ROUND(AVG(Average_User_Rating), 2)                              AS avg_rating,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                           AS avg_reviews,
    ROUND(AVG(CASE WHEN Free = 0
        THEN CAST(Price AS FLOAT) END), 2)         AS avg_paid_price,
    MAX(CAST(Reviews AS INT))                                       AS max_reviews
FROM appleAppData
GROUP BY Primary_Genre
ORDER BY avg_rating DESC;

-- Top 3 apps per genre by review count (RANK window function)
WITH genre_ranked AS (
    SELECT
        App_Name,
        Primary_Genre,
        Price,
        Free,
        Average_User_Rating,
        Reviews,
        Developer,
        RANK() OVER (
            PARTITION BY Primary_Genre
            ORDER BY CAST(Reviews AS INT) DESC
        ) AS genre_rank
    FROM appleAppData
    WHERE Average_User_Rating IS NOT NULL
)
SELECT *
FROM genre_ranked
WHERE genre_rank <= 3
ORDER BY Primary_Genre, genre_rank;

-- Monetization opportunity: genres where paid apps outperform free on ratings
WITH genre_split AS (
    SELECT
        Primary_Genre,
        ROUND(AVG(CASE WHEN Free = 1  THEN Average_User_Rating END), 2) AS avg_free_rating,
        ROUND(AVG(CASE WHEN Free = 0 THEN Average_User_Rating END), 2) AS avg_paid_rating,
        COUNT(CASE WHEN Free = 1  THEN 1 END)                           AS free_count,
        COUNT(CASE WHEN Free = 0 THEN 1 END)                           AS paid_count
    FROM appleAppData
    WHERE Average_User_Rating IS NOT NULL
    GROUP BY Primary_Genre
)
SELECT
    Primary_Genre,
    avg_free_rating,
    avg_paid_rating,
    ROUND(avg_paid_rating - avg_free_rating, 2)                    AS paid_rating_advantage,
    free_count,
    paid_count,
    ROUND(paid_count * 100.0 / (free_count + paid_count), 1)       AS pct_paid
FROM genre_split
WHERE avg_paid_rating IS NOT NULL
  AND avg_free_rating IS NOT NULL
ORDER BY paid_rating_advantage DESC;


-- ============================================================
-- SECTION 4: ADVANCED — GROWTH & TEMPORAL TRENDS
-- ============================================================

-- Year-over-year new app releases by genre (growth story)
SELECT
    STRFTIME('%Y', Released)                              AS release_year,
    Primary_Genre,
    COUNT(*)                                              AS new_apps,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)      AS new_paid_apps,
    ROUND(AVG(Average_User_Rating), 2)                    AS avg_rating
FROM appleAppData
WHERE Released IS NOT NULL
  AND STRFTIME('%Y', Released) BETWEEN '2013' AND '2021'
GROUP BY release_year, Primary_Genre
ORDER BY release_year DESC, new_apps DESC;

-- Developer productivity & quality: most prolific devs with their avg quality
SELECT
    Developer,
    DeveloperId,
    COUNT(*)                                               AS total_apps,
    ROUND(AVG(Average_User_Rating), 2)                     AS avg_rating,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)        AS paid_apps,
    ROUND(AVG(CASE WHEN Free = 0
        THEN CAST(Price AS FLOAT) END), 2) AS avg_paid_price
FROM appleAppData
WHERE Average_User_Rating IS NOT NULL
GROUP BY DeveloperId, Developer
HAVING COUNT(*) >= 10
ORDER BY total_apps DESC
LIMIT 20;

-- Engagement quartile analysis per genre (NTILE window function)
WITH quartiled AS (
    SELECT
        App_Name,
        Primary_Genre,
        Free,
        Average_User_Rating,
        CAST(Reviews AS INT)                              AS review_count,
        NTILE(4) OVER (
            PARTITION BY Primary_Genre
            ORDER BY CAST(Reviews AS INT)
        )                                                 AS engagement_quartile
    FROM appleAppData
    WHERE Reviews IS NOT NULL
      AND Average_User_Rating IS NOT NULL
)
SELECT
    Primary_Genre,
    engagement_quartile,
    COUNT(*)                                              AS app_count,
    ROUND(AVG(Average_User_Rating), 2)                    AS avg_rating,
    ROUND(AVG(review_count), 0)                           AS avg_reviews,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)       AS paid_apps
FROM quartiled
GROUP BY Primary_Genre, engagement_quartile
ORDER BY Primary_Genre, engagement_quartile;

-- SaaS growth lens: Productivity, Business, Finance, Education deep-dive
SELECT
    App_Name,
    Primary_Genre,
    Price,
    Free,
    Average_User_Rating,
    Reviews,
    Developer,
    STRFTIME('%Y', Updated)                               AS last_updated_year
FROM appleAppData
WHERE Primary_Genre IN ('Productivity', 'Business', 'Finance', 'Education')
  AND Average_User_Rating >= 4.0
  AND CAST(Reviews AS INT) >= 500
ORDER BY Primary_Genre, CAST(Reviews AS INT) DESC;

-- Executive KPI summary (single-row dashboard header)
SELECT
    COUNT(*)                                                        AS total_apps,
    COUNT(DISTINCT Primary_Genre)                                   AS total_genres,
    COUNT(DISTINCT DeveloperId)                                     AS total_developers,
    SUM(CASE WHEN Free = 1  THEN 1 ELSE 0 END)                AS free_apps,
    SUM(CASE WHEN Free = 0 THEN 1 ELSE 0 END)                AS paid_apps,
    ROUND(AVG(Average_User_Rating), 2)                              AS overall_avg_rating,
    ROUND(AVG(CASE WHEN Free = 0
        THEN CAST(Price AS FLOAT) END), 2)         AS avg_paid_price,
    MAX(CAST(Reviews AS INT))                                       AS highest_review_count,
    ROUND(AVG(CAST(Reviews AS FLOAT)), 0)                           AS avg_reviews_per_app
FROM appleAppData;
