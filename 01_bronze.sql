
CREATE SCHEMA IF NOT EXISTS oly_bronze;
CREATE SCHEMA IF NOT EXISTS oly_silver;
CREATE SCHEMA IF NOT EXISTS oly_gold;

DROP TABLE IF EXISTS oly_bronze.athlete_events;
CREATE TABLE oly_bronze.athlete_events (
  id     TEXT, name   TEXT, sex    TEXT, age    TEXT,
  height TEXT, weight TEXT, team   TEXT, noc    TEXT,
  games  TEXT, year   TEXT, season TEXT, city   TEXT,
  sport  TEXT, event  TEXT, medal  TEXT
);

DROP TABLE IF EXISTS oly_bronze.noc_regions;
CREATE TABLE oly_bronze.noc_regions (
  noc TEXT, region TEXT, notes TEXT
);

SELECT COUNT(*) FROM oly_bronze.athlete_events;
SELECT COUNT(*) FROM oly_bronze.noc_regions;
SELECT * FROM oly_bronze.athlete_events LIMIT 10;

SELECT
  COUNT(*) FILTER (WHERE medal  = 'NA') AS medal_na,
  COUNT(*) FILTER (WHERE age    = 'NA') AS age_na,
  COUNT(*) FILTER (WHERE height = 'NA') AS height_na,
  COUNT(*) FILTER (WHERE weight = 'NA') AS weight_na
FROM oly_bronze.athlete_events;

SELECT medal, COUNT(*) FROM oly_bronze.athlete_events GROUP BY medal;

SELECT COUNT(*) - COUNT(DISTINCT (id, name, sex, age, height, weight, team, noc,
                                  games, year, season, city, sport, event, medal)) AS exact_duplicates
FROM oly_bronze.athlete_events;

SELECT DISTINCT noc, team FROM oly_bronze.athlete_events WHERE noc = 'KAZ';

SELECT games, COUNT(DISTINCT city) AS cities
FROM oly_bronze.athlete_events GROUP BY games HAVING COUNT(DISTINCT city) > 1;

SELECT DISTINCT noc FROM oly_bronze.athlete_events
WHERE noc NOT IN (SELECT noc FROM oly_bronze.noc_regions);
