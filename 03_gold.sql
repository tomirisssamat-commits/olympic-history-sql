-- =====================================================================
-- 03_gold.sql  |  Слой GOLD: готовые представления (VIEW) для анализа
-- Медаль считаем один раз на (Игры + соревнование + тип медали),
-- иначе командная медаль повторится у каждого игрока.
-- =====================================================================

-- Медали Казахстана по видам спорта
CREATE OR REPLACE VIEW oly_gold.kaz_medals_by_sport AS
SELECT s.sport_name,
       COUNT(DISTINCT (p.game_id, p.event_id)) FILTER (WHERE m.medal_type = 'Gold')   AS gold,
       COUNT(DISTINCT (p.game_id, p.event_id)) FILTER (WHERE m.medal_type = 'Silver') AS silver,
       COUNT(DISTINCT (p.game_id, p.event_id)) FILTER (WHERE m.medal_type = 'Bronze') AS bronze,
       COUNT(DISTINCT (p.game_id, p.event_id, m.medal_type))                          AS total
FROM oly_silver.participations p
JOIN oly_silver.medals m ON m.participation_id = p.participation_id
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ'
GROUP BY s.sport_name;

-- Участие Казахстана по видам спорта (сколько спортсменов и сколько участий)
CREATE OR REPLACE VIEW oly_gold.kaz_participation_by_sport AS
SELECT s.sport_name,
       COUNT(DISTINCT p.athlete_id) AS athletes,
       COUNT(*)                     AS participations
FROM oly_silver.participations p
JOIN oly_silver.events e ON e.event_id = p.event_id
JOIN oly_silver.sports s ON s.sport_id = e.sport_id
WHERE p.noc = 'KAZ'
GROUP BY s.sport_name;

SELECT * FROM oly_gold.kaz_medals_by_sport ORDER BY total DESC;
SELECT * FROM oly_gold.kaz_participation_by_sport ORDER BY participations DESC;
