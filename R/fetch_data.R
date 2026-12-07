library(dplyr)
library(fitzRoy)

dir.create(path = "data/raw", recursive = TRUE, showWarnings = FALSE)

years <- 2015:2026

results_list <- lapply(years, function(year) {
  df_results <- fitzRoy::fetch_results(year, comp = "AFLM")
  df_results <- dplyr::select(df_results, where(~!is.list(.x)))
})

combined_results <- dplyr::bind_rows(results_list)
write.csv(combined_results, file = "data/raw/results.csv", row.names = FALSE)

# Fetches tips data for each year in years from 2017 and writes to a csv file.
for (year in years[years >= 2017]) {
  df_tips <- fitzRoy::fetch_squiggle_data(query = "tips", year = year)
  df_tips <- dplyr::select(df_tips, where(~!is.list(.x)))

  if (year == 2017) {
    write.table(df_tips, file = "data/raw/tips.csv", sep = ",",
                row.names = FALSE, col.names = TRUE)
  } else {
    write.table(df_tips, file = "data/raw/tips.csv", sep = ",",
                row.names = FALSE, col.names = FALSE, append = TRUE)
  }
}