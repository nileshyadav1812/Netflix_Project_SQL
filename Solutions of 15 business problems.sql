------ Netflix project Data Analysis using SQL
CREATE TABLE netflix
(
	show_id	VARCHAR(5),
	type    VARCHAR(10),
	title	VARCHAR(250),
	director VARCHAR(550),
	casts	VARCHAR(1050),
	country	VARCHAR(550),
	date_added	VARCHAR(55),
	release_year	INT,
	rating	VARCHAR(15),
	duration	VARCHAR(15),
	listed_in	VARCHAR(250),
	description VARCHAR(550)
);

SELECT * FROM netflix;

select count(*) as Total_content from netflix;

select distinct type  from netflix;

-- 15 Business Problems & Solutions...................

-- 1. Count the number of Movies vs TV Shows
SELECT 
type,
count(*) as total_content
 from netflix
 group by type;

-- 2. Find the most common rating for movies and TV shows
SELECT 
     type,
     rating
from     
(select 
	type,
    rating,
    count(*),
    RANK() over(partition by type order by count(*) DESC) as ranking
    from netflix
    group by 1,2
) as t1
where
    ranking=1; 

-- 3. List all movies released in a specific year (e.g., 2020)
-- filter 2020
-- movies

SELECT * FROM netflix
WHERE
     type ='movie'
     AND
     release_year = 2020;
     
-- 4. Find the top 5 countries with the most content on Netflix.

SELECT jt.country , count(show_id) as
Total_content
from netflix n,
JSON_TABLE(
  CONCAT('["',REPLACE(n.country,',','","'),'"]'),
'$[*]' COLUMNS(country varchar(550) path'$')
)jt
group by jt.country
order by Total_content DESC
limit 5;

-- 5. Identify the longest movie

SELECT * FROM netflix
WHERE
     type='Movie'
     and
     duration=(select max(duration) from netflix);
     
     
-- 6. Find content added in the last 5 years

SELECT * FROM netflix
WHERE
	STR_TO_DATE(date_added,'%M %e,%Y') >= CURDATE() - INTERVAL 5 year;
     

-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

SELECT * FROM netflix
WHERE director LIKE '%Rajiv Chilaka%'; 

-- 8. List all TV shows with more than 5 seasons

SELECT * FROM netflix
WHERE
      type = 'TV Show'
      AND
     SUBSTRING_INDEX(duration, ' ', 1) > 5  ; 

-- 9. Count the number of content items in each genre

SELECT
    TRIM(jt.genre) AS genre,
    COUNT(n.show_id) AS total_content
FROM netflix n
JOIN JSON_TABLE(
    CONCAT('["', REPLACE(n.listed_in, ',', '","'), '"]'),
    '$[*]' COLUMNS (
        genre VARCHAR(100) PATH '$'
    )
) jt
GROUP BY jt.genre
ORDER BY total_content DESC; 


-- 10.Find each year and the average numbers of content release in India on netflix. 
-- return top 5 year with highest avg content release!

SELECT
    YEAR(STR_TO_DATE(date_added, '%M %d, %Y')) AS year,
    COUNT(*) AS yearly_content,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM netflix WHERE country = 'India'),
        2
    ) AS avg_content_per_year

FROM netflix
WHERE country = 'India'
AND date_added IS NOT NULL

GROUP BY YEAR(STR_TO_DATE(date_added, '%M %d, %Y'))
ORDER BY year;
    

-- 11. List all movies that are documentaries

SELECT * FROM netflix
WHERE 
     listed_in LIKE '%documentaries%';
     
-- 12. Find all content without a director

SELECT * FROM netflix
WHERE
	director IS NULL
    OR TRIM(director) = '';
    
-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT * FROM netflix
WHERE 
     cast like '%Salman Khan%' 
     AND
     release_year > YEAR(CURDATE()) - 10;
     
-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.

SELECT
    TRIM(jt.actor) AS actors,
    COUNT(*) AS total_movies
FROM netflix,
JSON_TABLE(
    CONCAT('["', REPLACE(cast, ',', '","'), '"]'),
    '$[*]' COLUMNS (
        actor VARCHAR(255) PATH '$'
    )
) AS jt
WHERE country LIKE '%India%'
AND type = 'Movie'
AND cast IS NOT NULL
AND cast <> ''
GROUP BY actors
ORDER BY total_movies DESC
LIMIT 10;

-- 15.
-- Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
-- the description field. Label content containing these keywords as 'Bad' and all other 
-- content as 'Good'. Count how many items fall into each category.

WITH new_table AS
(
    SELECT *,
    CASE
        WHEN description LIKE '%kill%'
        OR description LIKE '%violence%'
        THEN 'Bad'
        ELSE 'Good'
    END AS category
    FROM netflix
)
SELECT
    category,
    COUNT(*) AS total_content
FROM new_table
GROUP BY category;

-- End of Project
