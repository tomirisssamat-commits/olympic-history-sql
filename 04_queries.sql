
SELECT * FROM oly_gold.kaz_medals_by_sport ORDER BY total DESC;

SELECT * FROM oly_gold.kaz_participation_by_sport
ORDER BY participations DESC LIMIT 5;

SELECT DISTINCT g.games_name
FROM oly_silver.participations p
JOIN oly_silver.games g ON g.game_id = p.game_id
WHERE p.noc = 'KAZ'
ORDER BY g.games_name;

SELECT s.sport_name, COUNT(*) AS participations
FROM oly_silver.participations p
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ'
GROUP BY s.sport_name
HAVING COUNT(*) >= 50
ORDER BY participations DESC;

SELECT CASE WHEN age IS NULL THEN 'нет данных'
            WHEN age < 20    THEN 'до 20'
            WHEN age < 30    THEN '20-29'
            ELSE '30+' END AS age_group,
       COUNT(*) AS participations
FROM oly_silver.participations
WHERE noc = 'KAZ'
GROUP BY age_group
ORDER BY participations DESC;

SELECT sport_name, total
FROM oly_gold.kaz_medals_by_sport
WHERE total > (SELECT AVG(total) FROM oly_gold.kaz_medals_by_sport)
ORDER BY total DESC;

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

SELECT a.sex, ROUND(AVG(p.height),1) AS avg_height, ROUND(AVG(p.weight),1) AS avg_weight
FROM oly_silver.participations p
JOIN oly_silver.athletes a ON a.athlete_id = p.athlete_id
WHERE p.noc = 'KAZ'
GROUP BY a.sex;
