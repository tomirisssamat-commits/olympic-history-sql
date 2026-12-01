# Olympic Medals Analysis: PostgreSQL Final Project

A PostgreSQL project built for the SQL course final assignment. Raw Olympic data is loaded into a database, cleaned in layers (bronze, silver, gold), split into 7 related tables and analysed with SQL. The analysis focuses on **Kazakhstan**.

## Project questions
- How many medals did Kazakhstan win in each sport?
- In which sport did Kazakhstan take part the most?
- How did the number of medals change from one Games to the next?
- Which sports had participation but no medals?

## Data source
- Dataset: **120 years of Olympic history: athletes and results**
- Author: Randi Griffin (Kaggle user `heesoo37`)
- Link: https://www.kaggle.com/datasets/heesoo37/120-years-of-olympic-history-athletes-and-results
- The author scraped the data from sports-reference.com in May 2018. It covers the Games from Athens 1896 to Rio 2016.
- Files used:
  - `athlete_events.csv` (271,116 rows, 15 columns): one row per athlete per event
  - `noc_regions.csv` (230 rows, 3 columns): country codes and region names
- The license and terms of use are listed on the Kaggle dataset page.
- The CSV files are not stored in this repository. Download them from the link above and use them as described in "How to run".

## Database design
The project uses three schemas, one for each processing layer:

| Layer | Schema | Content |
|---|---|---|
| Bronze | `oly_bronze` | Raw CSV data, all columns stored as TEXT |
| Silver | `oly_silver` | Cleaned data and 7 related tables |
| Gold | `oly_gold` | Views with ready-made results |

Tables in `oly_silver`:

| Table | Description | Keys |
|---|---|---|
| `countries` | NOC code and region | PK: `noc` |
| `athletes` | Athlete name and sex | PK: `athlete_id` |
| `games` | Games name, year, season, city | PK: `game_id` |
| `sports` | Sport names | PK: `sport_id` |
| `events` | Events of each sport | PK: `event_id`, FK: `sport_id` |
| `participations` | Who took part, where and in what (age, height, weight, team) | PK: `participation_id`, FK: `athlete_id`, `game_id`, `noc`, `event_id` |
| `medals` | Medal type for participations that won a medal | PK and FK: `participation_id` |

`participations` is the central table. Age, height and weight are stored there because they change from one Games to the next for the same athlete.

## Data cleaning (bronze to silver)
- The text value `'NA'` is converted to `NULL` (`NULLIF`).
- Text columns are cast to numbers: `age`, `height`, `weight`, `year`, `id`.
- Spaces around text values are removed (`TRIM`).
- Exact duplicate rows are removed (`SELECT DISTINCT`).
- Country codes that appear in the athlete data but not in `noc_regions` are added to `countries`.
- The flat cleaned table is split into 7 normalized tables with primary and foreign keys.

## Counting medals correctly
In the source data one row is one athlete. In a team event every team member has a row with the same medal. Counting rows would count a team medal many times, so medals are counted with `COUNT(DISTINCT ...)` on Games, event and medal type.

## How to run
1. Run the first part of `sql/01_bronze.sql` to create the schemas and the empty bronze tables.
2. Download the two CSV files from Kaggle. In DBeaver import them (right click on the table, Import Data, CSV) into `oly_bronze.athlete_events` and `oly_bronze.noc_regions`.
3. Run the checks at the end of `sql/01_bronze.sql` to inspect the raw data.
4. Run `sql/02_silver.sql` to clean the data and create the 7 tables.
5. Run `sql/03_gold.sql` to create the views.
6. Run the queries from `sql/04_queries.sql` one by one.

Requirements: PostgreSQL and DBeaver.

## Repository structure
```
sql/
  01_bronze.sql    schemas, raw tables, data checks
  02_silver.sql    cleaning and 7 related tables
  03_gold.sql      views for analysis
  04_queries.sql   analysis queries
README.md
```

## SQL concepts used
| Query | Question | Concepts |
|---|---|---|
| Q1 | Medals by sport | JOIN, GROUP BY, COUNT(DISTINCT), ORDER BY |
| Q2 | Sports with the most participations | ORDER BY, LIMIT |
| Q3 | Games where Kazakhstan took part | WHERE, DISTINCT |
| Q4 | Sports with at least 50 participations | HAVING |
| Q5 | Age groups of athletes | CASE |
| Q6 | Sports above the average medal count | subquery |
| Q7 | Top 3 Games per sport | RANK, PARTITION BY |
| Q8 | Best athlete per sport | ROW_NUMBER |
| Q9 | Change in medals between Games | LAG |
| Q10 | Sports with participation but no medals | EXCEPT |
| Q11 | Sports with medals for both Kazakhstan and Russia | INTERSECT |
| Q12 | Sports with gold or silver medals | UNION |
| Q13 | Average height and weight by sex | AVG, ROUND |

The scripts also use `CREATE TABLE`, `INSERT`, `UPDATE` and `DELETE`.

## Results
Run `sql/04_queries.sql` to get the results:
- Q1 shows medals of Kazakhstan by sport (gold, silver, bronze and total).
- Q2 shows the sports with the most participations.
- Q7 and Q9 show which Games were the most successful for each sport and how the medal count changed over time.

## Limitations
- The data ends in 2016, so later Games are not included.
- If the data lists several cities for one Games, only one city is stored in `games`.
