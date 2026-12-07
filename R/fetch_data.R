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

# Fetches tips for each season from 2017, combines them by column name,
# and writes one csv file.
tips_list <- lapply(years[years >= 2017], function(year) {
  df_tips <- fitzRoy::fetch_squiggle_data(query = "tips", year = year)
  dplyr::select(df_tips, where(~!is.list(.x)))
})

combined_tips <- dplyr::bind_rows(tips_list)
write.csv(combined_tips, file = "data/raw/tips.csv", row.names = FALSE)