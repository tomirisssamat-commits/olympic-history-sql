Olympic Medals: PostgreSQL Final Project

SQL final project (PostgreSQL + DBeaver). The goal is to clean raw Olympic data, build a relational database and answer questions about medals, with a focus on Kazakhstan.

Questions the project answers
How many medals did Kazakhstan win in each sport?
In which sport did Kazakhstan participate the most?
How did the number of medals change from one Games to the next?
(add your own questions here)
Data source
Kaggle: "120 years of Olympic history: athletes and results", author: rgriffin https://www.kaggle.com/heesoo37/120-years-of-olympic-history-athletes-and-results
Files used: athlete_events.csv, noc_regions.csv
The data was originally scraped from sports-reference.com and covers the Games from 1896 to 2016.
License: (check the Kaggle dataset page and write it here)
The CSV files are not stored in this repository (they are large). Download them from the link above.
Database structure (layers)
Layer	Schema	Content
Bronze	oly_bronze	raw CSV data, all columns as TEXT
Silver	oly_silver	cleaned data and 7 related tables
Gold	oly_gold	views with ready-made results

Tables in oly_silver: countries, athletes, games, sports, events, participations, medals. participations is the central table and references athletes, games, countries and events by foreign keys. medals stores only participations that won a medal.

Data cleaning (silver)
'NA' text values converted to NULL
text columns cast to numbers (age, height, weight, year)
exact duplicate rows removed with DISTINCT
(add what you found in your own data: counts of NA, duplicates, etc.)
How to run
Create the database objects and load the data: run sql/01_bronze.sql up to the import step.
Import the CSV files with DBeaver (right click on the table, Import Data, CSV) into oly_bronze.athlete_events and oly_bronze.noc_regions.
Run sql/02_silver.sql (cleaning and 7 tables).
Run sql/03_gold.sql (views).
Run the queries from sql/04_queries.sql one by one.
Main queries
File section	Question	SQL concepts
Q1	Medals by sport	JOIN, GROUP BY, COUNT(DISTINCT)
Q4	Sports with many participations	WHERE, GROUP BY, HAVING
Q5	Age groups	CASE
Q6	Sports above average	subquery
Q7	Top 3 Games per sport	RANK, PARTITION BY
Q8	Best athlete per sport	ROW_NUMBER
Q9	Change between Games	LAG
Q10-Q12	Sports without medals / shared / either	EXCEPT, INTERSECT, UNION

Note: in team sports the same medal appears in every team member's row, so medals are counted with COUNT(DISTINCT ...) on Games + event + medal type.

Results and conclusions

(write 3-5 sentences with your actual results, for example the sport with the most medals for Kazakhstan.)

Limitations
The dataset ends in 2016.
If one Games has several cities in the data, one city is stored in games.
