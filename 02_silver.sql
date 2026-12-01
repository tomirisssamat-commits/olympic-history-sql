-- =====================================================================
-- 02_silver.sql  |  Слой SILVER: чистка + 7 связанных таблиц
-- Запускай после того, как bronze загружен и проверен.
-- =====================================================================

-- ---------- Шаг 1. Очищенная плоская таблица ----------
-- NULLIF превращает 'NA' в настоящий NULL; CASE + ::INT меняет тип.
-- DISTINCT убирает полные дубликаты строк.
DROP TABLE IF EXISTS oly_silver.athlete_events_clean CASCADE;
CREATE TABLE oly_silver.athlete_events_clean AS
SELECT DISTINCT
  id::INT                                                          AS athlete_id,
  TRIM(name)                                                       AS name,
  NULLIF(NULLIF(TRIM(sex),  'NA'), '')                             AS sex,
  CASE WHEN age    IN ('NA','') THEN NULL ELSE age::NUMERIC::INT END AS age,
  CASE WHEN height IN ('NA','') THEN NULL ELSE height::NUMERIC END AS height,
  CASE WHEN weight IN ('NA','') THEN NULL ELSE weight::NUMERIC END AS weight,
  TRIM(team)                                                       AS team,
  TRIM(noc)                                                        AS noc,
  TRIM(games)                                                      AS games,
  year::INT                                                        AS year,
  TRIM(season)                                                     AS season,
  TRIM(city)                                                       AS city,
  TRIM(sport)                                                      AS sport,
  TRIM(event)                                                      AS event,
  NULLIF(NULLIF(TRIM(medal), 'NA'), '')                            AS medal
FROM oly_bronze.athlete_events;

-- Суррогатный ключ строки: станет participation_id
ALTER TABLE oly_silver.athlete_events_clean ADD COLUMN participation_id SERIAL;

SELECT COUNT(*) FROM oly_silver.athlete_events_clean;   -- должно быть <= bronze (разница = дубликаты)

-- ---------- Шаг 2. Семь таблиц (порядок важен из-за FOREIGN KEY) ----------

-- 1) countries
DROP TABLE IF EXISTS oly_silver.medals, oly_silver.participations, oly_silver.events,
                     oly_silver.sports, oly_silver.games, oly_silver.athletes, oly_silver.countries CASCADE;

CREATE TABLE oly_silver.countries (
  noc    TEXT PRIMARY KEY,
  region TEXT,
  notes  TEXT
);
INSERT INTO oly_silver.countries (noc, region, notes)
SELECT TRIM(noc), NULLIF(TRIM(region),''), NULLIF(TRIM(notes),'')
FROM oly_bronze.noc_regions;

-- Коды из athlete_events, которых не было в noc_regions (иначе FOREIGN KEY упадёт)
INSERT INTO oly_silver.countries (noc)
SELECT DISTINCT noc FROM oly_silver.athlete_events_clean
WHERE noc NOT IN (SELECT noc FROM oly_silver.countries);

-- UPDATE: помечаем страны без региона
UPDATE oly_silver.countries SET region = 'Unknown' WHERE region IS NULL;

-- 2) athletes (один человек = одна строка)
CREATE TABLE oly_silver.athletes (
  athlete_id INT PRIMARY KEY,
  name       TEXT NOT NULL,
  sex        TEXT
);
INSERT INTO oly_silver.athletes (athlete_id, name, sex)
SELECT athlete_id, MIN(name), MIN(sex)
FROM oly_silver.athlete_events_clean
GROUP BY athlete_id;

-- 3) games (если у Игр несколько городов, берём MIN(city), см. проверку 5 в bronze)
CREATE TABLE oly_silver.games (
  game_id    SERIAL PRIMARY KEY,
  games_name TEXT UNIQUE NOT NULL,
  year       INT,
  season     TEXT,
  city       TEXT
);
INSERT INTO oly_silver.games (games_name, year, season, city)
SELECT games, MIN(year), MIN(season), MIN(city)
FROM oly_silver.athlete_events_clean
GROUP BY games;

-- 4) sports
CREATE TABLE oly_silver.sports (
  sport_id   SERIAL PRIMARY KEY,
  sport_name TEXT UNIQUE NOT NULL
);
INSERT INTO oly_silver.sports (sport_name)
SELECT DISTINCT sport FROM oly_silver.athlete_events_clean;

-- 5) events (FK -> sports)
CREATE TABLE oly_silver.events (
  event_id   SERIAL PRIMARY KEY,
  event_name TEXT NOT NULL,
  sport_id   INT NOT NULL REFERENCES oly_silver.sports(sport_id),
  UNIQUE (event_name, sport_id)
);
INSERT INTO oly_silver.events (event_name, sport_id)
SELECT DISTINCT c.event, s.sport_id
FROM oly_silver.athlete_events_clean c
JOIN oly_silver.sports s ON s.sport_name = c.sport;

-- 6) participations: центр схемы (FK -> athletes, games, countries, events)
CREATE TABLE oly_silver.participations (
  participation_id INT PRIMARY KEY,
  athlete_id INT  NOT NULL REFERENCES oly_silver.athletes(athlete_id),
  game_id    INT  NOT NULL REFERENCES oly_silver.games(game_id),
  noc        TEXT NOT NULL REFERENCES oly_silver.countries(noc),
  event_id   INT  NOT NULL REFERENCES oly_silver.events(event_id),
  age INT, height NUMERIC, weight NUMERIC, team TEXT
);
INSERT INTO oly_silver.participations
  (participation_id, athlete_id, game_id, noc, event_id, age, height, weight, team)
SELECT c.participation_id, c.athlete_id, g.game_id, c.noc, e.event_id,
       c.age, c.height, c.weight, c.team
FROM oly_silver.athlete_events_clean c
JOIN oly_silver.games  g ON g.games_name = c.games
JOIN oly_silver.sports s ON s.sport_name = c.sport
JOIN oly_silver.events e ON e.event_name = c.event AND e.sport_id = s.sport_id;

-- 7) medals: только участия, где была медаль
CREATE TABLE oly_silver.medals (
  participation_id INT PRIMARY KEY REFERENCES oly_silver.participations(participation_id),
  medal_type TEXT NOT NULL CHECK (medal_type IN ('Gold','Silver','Bronze'))
);
INSERT INTO oly_silver.medals (participation_id, medal_type)
SELECT participation_id, medal
FROM oly_silver.athlete_events_clean
WHERE medal IS NOT NULL;

-- DELETE: убираем спортсменов без единого участия (обычно удалит 0 строк, это проверка целостности)
DELETE FROM oly_silver.athletes a
WHERE NOT EXISTS (SELECT 1 FROM oly_silver.participations p WHERE p.athlete_id = a.athlete_id);

-- ---------- Проверка ----------
SELECT 'clean' AS t, COUNT(*) FROM oly_silver.athlete_events_clean
UNION ALL SELECT 'participations', COUNT(*) FROM oly_silver.participations  -- должно совпасть с clean
UNION ALL SELECT 'athletes',  COUNT(*) FROM oly_silver.athletes
UNION ALL SELECT 'countries', COUNT(*) FROM oly_silver.countries
UNION ALL SELECT 'games',     COUNT(*) FROM oly_silver.games
UNION ALL SELECT 'sports',    COUNT(*) FROM oly_silver.sports
UNION ALL SELECT 'events',    COUNT(*) FROM oly_silver.events
UNION ALL SELECT 'medals',    COUNT(*) FROM oly_silver.medals;
