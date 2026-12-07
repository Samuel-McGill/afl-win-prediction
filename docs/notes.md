## Results
- There is an inconsistent number of columns when grabbing data from 2015 to 2026. 62 fields vs 74 fields, will look into this later.

## Tips
- Squiggle only has tipping data from 2017. I might just end up using data from only 2017 through to 2026 for all aspects. This is still a decades worth of data and arguably more relevant for predicting the result of future matches anyway. I think I will keep 2016 and 2015 data when it comes to results, these will be useful for predicting 2017 matches and then comparing against the tipping data is good.
- Squiggle has a tip column which I will use to split exact 50/50 cases. e.g. h_probability == 0.5

## Odds
- Footywire odds ended in 2020, using manually downloaded excel from https://www.aussportsbetting.com/data/ instead (7/11/2026).
- Something to note is that the data's boolean for finals is "Play Off Game?" Which is different terminology from standard AFL usage of "Finals".

## Database
- Creating the database from raw data the bettings odds excel returned a lot of "Unnamed" rows, this is because row 1 in the excel document is formatted to not have headers. I had to add header=1 to the python script read_excel function to fix this.
- Raw AFL columns contain full stops, must be double quoted in SQL.
- There are two venues that appear only in the Footywire odds data, these are Football Park in South Australia and Blacktown in New South Wales. I have added them to the venue list but they likely will not show up in any matches that are being analysed because the games were played before 2015.
- Needed three different spellings for Cazaly's Stadium in the venue_aliases table because each csv/excel spells it slightly differently.
- Made some errors with the proper way to create an SQL script. I was putting DROP TABLE IF EXISTS "table name" before immediately writing each table, when I should be putting them all at the top of the script in the order of dependancy.
- The table tips starts at gameid 415 which is 2017 Round 1. This is because gameid 1 is 2015 Round 1 and the tipping data starts from 2017 onwards.
- A lot of tipping source do not give a margin probability so it is returned NULL in the database. I will ignore nulls, predicted margin is an important stat to have.
- Round 14 2015 Adelaide vs Geelong does not show up in the odds table. This is because the match was cancelled and there are no odds for it. I am leaving this as is, gameid skips from 115 to 117 anyway so there is no real issue.
- Grand Final 2015 had home and away team swapped, 2026 Wildcard Final Western Bulldogs vs Collingwood had the date wrong by one day. I added logic to make sure it pulls unique games that are two teams playing on a day within a given range of one day either side of the date in raw_results. This has fixed gaps in the data.
- Created script checks.sql to check if all the data is correct and ready to use.
- Added checks.sql, a script that outputs PASS or FAIL based on checks to see if the data tables have been successfully created. If all checks are PASS then analysis can begin.
- Games 375 and 1489 have favourite odds of 1.0 (probably rounded from being < 1.005). Kept this in the database, the margin-removal rescaling keeps the probablility of a win in these matches below 1 so nothing will break.
- team_games displays a row for each game from each team's perspective, effectively having double the rows of games.

## Notebook
- Searched for optimal K, HGA, C values for the best Brier score using ranges of each. Resulted in an optimal K, HGA, C of 40, 50, 0.4.
- ELO Accuracy, Brier, Bits score of 2023-2026 seasons (including draws): 0.6795612009237876 0.19710012801506727 139.41881529132706


## General Notes
- Not sure if the footywire odds' home team matches the home team of the squiggle tipping data. Especially for finals. This could be an issue in the future, a quick look shows that the home teams do match and this shouldn't be an issue.
- Deleted load_raw.py and added the function into the new build_db.py file. The scripts are both small and load_raw.py was just one single function. Having them both in the one file is cleaner.

## GLM
- Used R to create a generalised linear model and to predict the outcome of games. Comparing this method to ELO too see which is more effective.
- GLM Accuracy, Brier, Bits score of 2023-2026 seasons (excluding draws): 0.6861143523920653, 0.19793860857698778, 145.41484998595627
- ELO Accuracy, Brier, Bits score of 2023-2026 seasons (excluding draws): 0.6814469078179697, 0.19893759089981922, 140.16762043384495
- Adding recent scoring margin and interstate travel to Elo improved every metric on the 2023–2026 test seasons (Brier 0.1989 → 0.1979, bits 140.2 → 145.4), a small but consistent gain, suggesting Elo already captures most of the predictive signal. Due to the sample size being somewhat small this could be due to luck.
- The GLM outperformed ELO in three out of the four test seasons. In 2024 ELO had a more favourable Brier score however the differential was only 0.0005.

## Comparison
- In comparing all Squiggle models + Bookies to my GLM and ELO models. There are 21 models to rank based on Brier score. The GLM model ranks 19th and the ELO model ranks 21st.
- The betting odds ranked first which is expected.
- GLM brier score is -0.0079 compared to the betting odds, which is quite significant.
- The GLM is in a close range between a few other tipping sources, I imagine their ranks could probably swap depending on the volatility of the season but its still a basic model and that is just left up to chance.
- The following squiggle models were dropped from the final comparison due to NA values in the data: The Arc, Figuring Footy, PlusSixOne, Swinburne, HPN, Massey Ratings, AFL Gains, Fat Stats, AFL_GO, The Flag, The Cruncher, Cheap Stats, The Footycast, Data by Josh, AFL Scorigami, Hyperion, footycharts, What Snoo Thinks, Winnable, Informed Stats, HBin, In The Game, Holy Grail Ratings
