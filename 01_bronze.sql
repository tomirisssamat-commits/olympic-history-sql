-- =====================================================================
-- 01_bronze.sql  |  Слой BRONZE: сырые данные, ничего не меняем
-- Датасет: Kaggle "120 years of Olympic history" (rgriffin)
-- Файлы: athlete_events.csv, noc_regions.csv
-- =====================================================================

-- Схемы = папки внутри базы. Одна схема на один слой.
CREATE SCHEMA IF NOT EXISTS oly_bronze;
CREATE SCHEMA IF NOT EXISTS oly_silver;
CREATE SCHEMA IF NOT EXISTS oly_gold;

-- Все колонки TEXT: так CSV загрузится без ошибок типов.
-- Преобразование типов делаем позже, в oly_silver.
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

-- >>> ТЕПЕРЬ загрузи CSV через DBeaver:
-- правая кнопка на таблицу -> Import Data -> CSV (запятая, UTF-8, заголовок включён)

-- ---------- Проверка загрузки ----------
SELECT COUNT(*) FROM oly_bronze.athlete_events;   -- ожидаем ~271116
SELECT COUNT(*) FROM oly_bronze.noc_regions;
SELECT * FROM oly_bronze.athlete_events LIMIT 10;

-- ---------- Разведка данных (что именно грязное) ----------
-- 1) Сколько 'NA' в колонках
SELECT
  COUNT(*) FILTER (WHERE medal  = 'NA') AS medal_na,
  COUNT(*) FILTER (WHERE age    = 'NA') AS age_na,
  COUNT(*) FILTER (WHERE height = 'NA') AS height_na,
  COUNT(*) FILTER (WHERE weight = 'NA') AS weight_na
FROM oly_bronze.athlete_events;

-- 2) Какие значения бывают в Medal
SELECT medal, COUNT(*) FROM oly_bronze.athlete_events GROUP BY medal;

-- 3) Сколько полных дубликатов строк (all columns)
SELECT COUNT(*) - COUNT(DISTINCT (id, name, sex, age, height, weight, team, noc,
                                  games, year, season, city, sport, event, medal)) AS exact_duplicates
FROM oly_bronze.athlete_events;

-- 4) Как записан Казахстан
SELECT DISTINCT noc, team FROM oly_bronze.athlete_events WHERE noc = 'KAZ';

-- 5) Есть ли Игры с несколькими городами (повлияет на таблицу games)
SELECT games, COUNT(DISTINCT city) AS cities
FROM oly_bronze.athlete_events GROUP BY games HAVING COUNT(DISTINCT city) > 1;

-- 6) Есть ли коды NOC в данных, которых нет в noc_regions
SELECT DISTINCT noc FROM oly_bronze.athlete_events
WHERE noc NOT IN (SELECT noc FROM oly_bronze.noc_regions);
