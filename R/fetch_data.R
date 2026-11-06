library(dplyr)
library(fitzRoy)

years <- 2015:2026

# Fetches results data for each year in years and writes to a csv file.
for (year in years) {
 df_results <- fetch_results(year, comp = "AFLM")
 df_results <- dplyr::select(df_results, where(~!is.list(.x)))

 if (year == 2015) {
   write.table(df_results, file = "data/raw/results.csv", sep = ",",
               row.names = FALSE, col.names = TRUE)
 }
 else {
   write.table(df_results, file = "data/raw/results.csv", sep = ",",
               row.names = FALSE, col.names = FALSE, append = TRUE)
 }
}

# Fetches tips data for each year in years from 2017 and writes to a csv file.
for (year in years[years >= 2017]) {
  df_tips <- fetch_squiggle_data(query = "tips", year = year)
  df_tips <- dplyr::select(df_tips, where(~!is.list(.x)))

  if (year == 2017) {
    write.table(df_tips, file = "data/raw/tips.csv", sep = ",",
                row.names = FALSE, col.names = TRUE)
  }
  else {
    write.table(df_tips, file = "data/raw/tips.csv", sep = ",",
                row.names = FALSE, col.names = FALSE, append = TRUE)
  }
}