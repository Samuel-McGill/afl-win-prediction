library(dplyr)
library(fitzRoy)

results_2024 <- fetch_results(2024, comp = "AFLM")

results_2024 <- dplyr::select(results_2024, where(~!is.list(.x)))


write.csv(results_2024, "data/raw/results_2024.csv", row.names = FALSE)