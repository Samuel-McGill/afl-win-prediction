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

## General Notes
- Not sure if the footywire odds' home team matches the home team of the squiggle tipping data. Especially for finals. This could be an issue in the future, a quick look shows that the home teams do match and this shouldn't be an issue.