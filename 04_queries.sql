-- =====================================================================
-- 04_queries.sql  |  Запросы проекта: вопрос -> концепция SQL
-- Перед защитой объясни каждый запрос своими словами.
-- =====================================================================

-- Q1. Сколько медалей Казахстан получил в каждом виде спорта?
-- Концепции: VIEW, JOIN, GROUP BY, COUNT(DISTINCT), ORDER BY
SELECT * FROM oly_gold.kaz_medals_by_sport ORDER BY total DESC;

-- Q2. В каком виде спорта Казахстан участвовал больше всего?
-- Концепции: ORDER BY, LIMIT
SELECT * FROM oly_gold.kaz_participation_by_sport
ORDER BY participations DESC LIMIT 5;

-- Q3. В каких Играх участвовал Казахстан?
-- Концепции: WHERE, DISTINCT, ORDER BY
SELECT DISTINCT g.games_name
FROM oly_silver.participations p
JOIN oly_silver.games g ON g.game_id = p.game_id
WHERE p.noc = 'KAZ'
ORDER BY g.games_name;

-- Q4. Виды спорта, где у Казахстана не меньше 50 участий (порог можно менять)
-- Концепции: HAVING (фильтр групп ПОСЛЕ подсчёта COUNT, в WHERE так нельзя)
SELECT s.sport_name, COUNT(*) AS participations
FROM oly_silver.participations p
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ'
GROUP BY s.sport_name
HAVING COUNT(*) >= 50
ORDER BY participations DESC;

-- Q5. Возрастные группы казахстанских участников
-- Концепции: CASE, GROUP BY
SELECT CASE WHEN age IS NULL THEN 'нет данных'
            WHEN age < 20    THEN 'до 20'
            WHEN age < 30    THEN '20-29'
            ELSE '30+' END AS age_group,
       COUNT(*) AS participations
FROM oly_silver.participations
WHERE noc = 'KAZ'
GROUP BY age_group
ORDER BY participations DESC;

-- Q6. Виды спорта, где медалей больше среднего по всем видам спорта Казахстана
-- Концепции: подзапрос
SELECT sport_name, total
FROM oly_gold.kaz_medals_by_sport
WHERE total > (SELECT AVG(total) FROM oly_gold.kaz_medals_by_sport)
ORDER BY total DESC;

-- Q7. Лучшие 3 Игр по числу медалей в каждом виде спорта (Казахстан)
-- Концепции: оконная функция RANK() + PARTITION BY, подзапрос в FROM
SELECT * FROM (
  SELECT s.sport_name, g.games_name,
         COUNT(DISTINCT (p.event_id, m.medal_type)) AS medals,
         RANK() OVER (PARTITION BY s.sport_name
                      ORDER BY COUNT(DISTINCT (p.event_id, m.medal_type)) DESC) AS rnk
  FROM oly_silver.participations p
  JOIN oly_silver.medals m ON m.participation_id = p.participation_id
  JOIN oly_silver.games  g ON g.game_id = p.game_id
  JOIN oly_silver.events e ON e.event_id = p.event_id
  JOIN oly_silver.sports s ON s.sport_id = e.sport_id
  WHERE p.noc = 'KAZ'
  GROUP BY s.sport_name, g.games_name
) t
WHERE rnk <= 3
ORDER BY sport_name, rnk;

-- Q8. Лучший спортсмен Казахстана по медалям в каждом виде спорта
-- Концепции: ROW_NUMBER() + PARTITION BY (всегда один "первый" на группу)
SELECT * FROM (
  SELECT s.sport_name, a.name, COUNT(*) AS medals,
         ROW_NUMBER() OVER (PARTITION BY s.sport_name ORDER BY COUNT(*) DESC) AS rn
  FROM oly_silver.participations p
  JOIN oly_silver.medals   m ON m.participation_id = p.participation_id
  JOIN oly_silver.athletes a ON a.athlete_id = p.athlete_id
  JOIN oly_silver.events   e ON e.event_id = p.event_id
  JOIN oly_silver.sports   s ON s.sport_id = e.sport_id
  WHERE p.noc = 'KAZ'
  GROUP BY s.sport_name, a.name
) t
WHERE rn = 1
ORDER BY medals DESC;

-- Q9. Динамика медалей Казахстана от Игр к Играм (внутри сезона)
-- Концепции: LAG()
SELECT year, season, games_name, medals,
       medals - LAG(medals) OVER (PARTITION BY season ORDER BY year) AS change_vs_previous
FROM (
  SELECT g.year, g.season, g.games_name,
         COUNT(DISTINCT (p.event_id, m.medal_type)) AS medals
  FROM oly_silver.participations p
  JOIN oly_silver.medals m ON m.participation_id = p.participation_id
  JOIN oly_silver.games  g ON g.game_id = p.game_id
  WHERE p.noc = 'KAZ'
  GROUP BY g.year, g.season, g.games_name
) t
ORDER BY season, year;

-- Q10. Виды спорта, где Казахстан участвовал, но медалей не получил
-- Концепции: EXCEPT
SELECT s.sport_name
FROM oly_silver.participations p
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ'
EXCEPT
SELECT s.sport_name
FROM oly_silver.participations p
JOIN oly_silver.medals m ON m.participation_id = p.participation_id
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ';

-- Q11. Виды спорта, где медали есть и у Казахстана, и у России
-- Концепции: INTERSECT
SELECT s.sport_name
FROM oly_silver.participations p
JOIN oly_silver.medals m ON m.participation_id = p.participation_id
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ'
INTERSECT
SELECT s.sport_name
FROM oly_silver.participations p
JOIN oly_silver.medals m ON m.participation_id = p.participation_id
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'RUS';

-- Q12. Виды спорта, где Казахстан брал золото ИЛИ серебро
-- Концепции: UNION (убирает повторы)
SELECT s.sport_name
FROM oly_silver.participations p
JOIN oly_silver.medals m ON m.participation_id = p.participation_id
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ' AND m.medal_type = 'Gold'
UNION
SELECT s.sport_name
FROM oly_silver.participations p
JOIN oly_silver.medals m ON m.participation_id = p.participation_id
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ' AND m.medal_type = 'Silver';

-- Q13. Средний рост и вес участников Казахстана по полу
-- Концепции: агрегаты AVG, JOIN, GROUP BY (NULL при AVG игнорируются)
SELECT a.sex, ROUND(AVG(p.height),1) AS avg_height, ROUND(AVG(p.weight),1) AS avg_weight
FROM oly_silver.participations p
JOIN oly_silver.athletes a ON a.athlete_id = p.athlete_id
WHERE p.noc = 'KAZ'
GROUP BY a.sex;
