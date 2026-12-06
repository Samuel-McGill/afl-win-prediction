AFL Win Prediction: Logistic Regression
================

## Data

The model uses games from 2017 onwards, joining the SQL features to each
game’s pre-game ELO rating. Drawn games are removed because binomial
logistic regression requires a win (1) or a loss (0).

``` sql
SELECT
    gf.*,
    h.h2h_winrate,
    e.home_pre_ratings - e.away_pre_ratings AS elo_diff
FROM game_features AS gf
LEFT JOIN head_to_head AS h ON h.game_id = gf.game_id
INNER JOIN elo_predictions AS e ON e.game_id = gf.game_id
WHERE gf.season >= 2017
  AND gf.home_win != 0.5
```

``` r
nrow(glm_data) # expected 2044 (2455-411)
```

    ## [1] 2044

``` r
glimpse(glm_data) # make sure all outputs look correct
```

    ## Rows: 2,044
    ## Columns: 18
    ## $ game_id            <int> 415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 4…
    ## $ season             <int> 2017, 2017, 2017, 2017, 2017, 2017, 2017, 2017, 201…
    ## $ home_avg_margin    <dbl> -19.6, 14.2, 9.0, 25.6, -31.6, -22.0, -32.2, 16.8, …
    ## $ away_avg_margin    <dbl> -39.8, 15.6, -12.0, -1.0, -2.0, -69.2, 10.8, 31.6, …
    ## $ avg_margin_diff    <dbl> 20.2, -1.4, 21.0, 26.6, -29.6, 47.2, -43.0, -14.8, …
    ## $ home_winrate       <dbl> 0.2, 0.4, 0.6, 0.6, 0.4, 0.0, 0.0, 0.6, 0.2, 0.4, 1…
    ## $ away_winrate       <dbl> 0.2, 0.8, 0.6, 0.4, 0.4, 0.2, 0.8, 0.6, 0.8, 0.2, 0…
    ## $ winrate_diff       <dbl> 0.0, -0.4, 0.0, 0.2, 0.0, -0.2, -0.8, 0.0, -0.6, 0.…
    ## $ home_rest_days     <int> NA, NA, NA, NA, NA, NA, NA, NA, NA, 7, 7, 7, 6, 7, …
    ## $ away_rest_days     <int> NA, NA, NA, NA, NA, NA, NA, NA, NA, 6, 6, 6, 7, 7, …
    ## $ rest_days_diff     <int> NA, NA, NA, NA, NA, NA, NA, NA, NA, 1, 1, 1, -1, 0,…
    ## $ home_is_interstate <int> 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, …
    ## $ away_is_interstate <int> 0, 0, 0, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, …
    ## $ interstate_diff    <int> 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, -1, -1, -1, -1, -…
    ## $ home_win           <dbl> 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 1, …
    ## $ home_margin        <int> -43, -14, -30, -28, 25, -2, -43, 56, -42, 19, 23, -…
    ## $ h2h_winrate        <dbl> 0.0000000, 0.0000000, 1.0000000, 1.0000000, 0.33333…
    ## $ elo_diff           <dbl> -60.49774, -140.08043, 40.35942, 110.36029, -213.07…

## Missing values

Round 1 of 2017 has missing rest day values as its the beginning of the
data. The rest days for this round were filled with the median rest days
across seasons 2017-2020.

``` r
rest_days_median <- glm_data %>%
  filter(season %in% 2017:2020) %>%
  summarise(
    med_home = median(home_rest_days, na.rm = TRUE),
    med_away = median(away_rest_days, na.rm = TRUE)
  )

glm_data <- glm_data %>%
  mutate(
    home_rest_days = coalesce(home_rest_days, rest_days_median$med_home),
    away_rest_days = coalesce(away_rest_days, rest_days_median$med_away),
    rest_days_diff = coalesce(rest_days_diff, home_rest_days - away_rest_days)
  )

colSums(is.na(glm_data)) # Expected 0 in all.
```

    ##            game_id             season    home_avg_margin    away_avg_margin 
    ##                  0                  0                  0                  0 
    ##    avg_margin_diff       home_winrate       away_winrate       winrate_diff 
    ##                  0                  0                  0                  0 
    ##     home_rest_days     away_rest_days     rest_days_diff home_is_interstate 
    ##                  0                  0                  0                  0 
    ## away_is_interstate    interstate_diff           home_win        home_margin 
    ##                  0                  0                  0                  0 
    ##        h2h_winrate           elo_diff 
    ##                  0                  0

## Train / validation / test split

The data was split into three different periods. Train (2017-2020),
Validation (2021-2022), and Test (2023-2026)

``` r
glm_train <- glm_data %>%
  filter(season >= 2017 & season <= 2020)
glm_valid <- glm_data %>%
  filter(season >= 2021 & season <= 2022)
glm_test <- glm_data %>%
  filter(season >= 2023 & season <= 2026)

# Check
print(nrow(glm_train) + nrow(glm_valid) + nrow(glm_test))
```

    ## [1] 2044

## Feature selection

Each feature was first added to ELO on its own and scored on the 2021
and 2022 validation seasons. Only recent margin and interstate travel
improved the ELO.

``` r
# Loop of individual predictors
formulas <- c(
  "home_win ~ elo_diff",
  "home_win ~ elo_diff + interstate_diff",
  "home_win ~ elo_diff + rest_days_diff",
  "home_win ~ elo_diff + avg_margin_diff",
  "home_win ~ elo_diff + winrate_diff",
  "home_win ~ elo_diff + h2h_winrate"
)

glm_results <- data.frame(formula = character(), brier = numeric())

for (f in formulas) {
  model <- glm(as.formula(f), family = binomial, data = glm_train)
  p <- predict(model, newdata = glm_valid, type = "response")
  brier <- mean((p - glm_valid$home_win)^2)
  glm_results <- rbind(glm_results, data.frame(formula = f, brier = brier))
}

glm_results[order(glm_results$brier), ]
```

    ##                                 formula     brier
    ## 4 home_win ~ elo_diff + avg_margin_diff 0.2082712
    ## 2 home_win ~ elo_diff + interstate_diff 0.2100838
    ## 1                   home_win ~ elo_diff 0.2112154
    ## 6     home_win ~ elo_diff + h2h_winrate 0.2112524
    ## 3  home_win ~ elo_diff + rest_days_diff 0.2112778
    ## 5    home_win ~ elo_diff + winrate_diff 0.2113995

``` r
knitr::kable(glm_results[order(glm_results$brier), ], digits = 4)
```

|     | formula                               |  brier |
|:----|:--------------------------------------|-------:|
| 4   | home_win ~ elo_diff + avg_margin_diff | 0.2083 |
| 2   | home_win ~ elo_diff + interstate_diff | 0.2101 |
| 1   | home_win ~ elo_diff                   | 0.2112 |
| 6   | home_win ~ elo_diff + h2h_winrate     | 0.2113 |
| 3   | home_win ~ elo_diff + rest_days_diff  | 0.2113 |
| 5   | home_win ~ elo_diff + winrate_diff    | 0.2114 |

``` r
# Elo captures most of the information, the only predictors that add any information are recent margin and travel
```

Round 2 of the feature selection combines the features that improved ELO
and tested them as well as a combination of both predictors to see if
they further improved ELO.

``` r
formulas <- c(
  "home_win ~ elo_diff",
  "home_win ~ elo_diff + avg_margin_diff",
  "home_win ~ elo_diff + interstate_diff",
  "home_win ~ elo_diff + avg_margin_diff + interstate_diff"
)

glm_results_refined <- data.frame(formula = character(), brier = numeric())

for (f in formulas) {
  model <- glm(as.formula(f), family = binomial, data = glm_train)
  p <- predict(model, newdata = glm_valid, type = "response")
  brier <- mean((p - glm_valid$home_win)^2)
  glm_results_refined <- rbind(glm_results_refined,
                               data.frame(formula = f, brier = brier))
}

glm_results_refined[order(glm_results_refined$brier), ]
```

    ##                                                   formula     brier
    ## 4 home_win ~ elo_diff + avg_margin_diff + interstate_diff 0.2072315
    ## 2                   home_win ~ elo_diff + avg_margin_diff 0.2082712
    ## 3                   home_win ~ elo_diff + interstate_diff 0.2100838
    ## 1                                     home_win ~ elo_diff 0.2112154

``` r
knitr::kable(glm_results_refined[order(glm_results_refined$brier), ], digits = 4)
```

|     | formula                                                 |  brier |
|:----|:--------------------------------------------------------|-------:|
| 4   | home_win ~ elo_diff + avg_margin_diff + interstate_diff | 0.2072 |
| 2   | home_win ~ elo_diff + avg_margin_diff                   | 0.2083 |
| 3   | home_win ~ elo_diff + interstate_diff                   | 0.2101 |
| 1   | home_win ~ elo_diff                                     | 0.2112 |

## Chosen model

``` r
chosen_model <- glm(home_win ~ elo_diff + avg_margin_diff + interstate_diff, 
                    family = binomial, data = glm_train)

summary(chosen_model)
```

    ## 
    ## Call:
    ## glm(formula = home_win ~ elo_diff + avg_margin_diff + interstate_diff, 
    ##     family = binomial, data = glm_train)
    ## 
    ## Coefficients:
    ##                   Estimate Std. Error z value Pr(>|z|)    
    ## (Intercept)      0.1741443  0.1099495   1.584   0.1132    
    ## elo_diff         0.0052553  0.0008872   5.924 3.15e-09 ***
    ## avg_margin_diff  0.0058875  0.0037487   1.571   0.1163    
    ## interstate_diff -0.2697470  0.1469139  -1.836   0.0663 .  
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## (Dispersion parameter for binomial family taken to be 1)
    ## 
    ##     Null deviance: 1061.81  on 776  degrees of freedom
    ## Residual deviance:  958.26  on 773  degrees of freedom
    ## AIC: 966.26
    ## 
    ## Number of Fisher Scoring iterations: 4

The most effective model is using the predictors elo_diff,
avg_margin_diff and interstate_diff. elo_diff, each 100 elo points ahead
multiplies the home teams odds by exp(0.526) ≈ 1.7 mult each 10 points
of better recent average margin multiplies the odds by exp(0.059) ≈ 1.06
mult when the away team travels interstate (diff = -1) home team odds \*
exp(0.27) ≈ 1.31 mult when the home team travels interstate (diff = +1)
home team odds / exp(0.27) ≈ 0.76 mult

The usual rule for predictors is keep if p value is lower than 0.05. The
decision is to keep both avg_margin_diff and interstate_diff as they
seem to have modest, borderline significant effects.

## Final fit test

``` r
glm_combined <- bind_rows(glm_train, glm_valid)

model <- glm(home_win ~ elo_diff + avg_margin_diff + interstate_diff, 
             family = binomial, data = glm_combined)
p <- predict(model, newdata = glm_test, type = "response")
brier <- mean((p - glm_test$home_win)^2)
print(brier)
```

    ## [1] 0.1979386

``` r
summary(model)
```

    ## 
    ## Call:
    ## glm(formula = home_win ~ elo_diff + avg_margin_diff + interstate_diff, 
    ##     family = binomial, data = glm_combined)
    ## 
    ## Coefficients:
    ##                   Estimate Std. Error z value Pr(>|z|)    
    ## (Intercept)      0.1738755  0.0894646   1.944  0.05195 .  
    ## elo_diff         0.0048303  0.0007262   6.652 2.89e-11 ***
    ## avg_margin_diff  0.0094694  0.0030459   3.109  0.00188 ** 
    ## interstate_diff -0.2492155  0.1184298  -2.104  0.03535 *  
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## (Dispersion parameter for binomial family taken to be 1)
    ## 
    ##     Null deviance: 1623.6  on 1186  degrees of freedom
    ## Residual deviance: 1450.9  on 1183  degrees of freedom
    ## AIC: 1458.9
    ## 
    ## Number of Fisher Scoring iterations: 4

``` r
glm_predictions <- data.frame(game_id = glm_test$game_id, home_prob = p)
dbWriteTable(con, "glm_predictions", glm_predictions, overwrite = TRUE)
nrow(glm_predictions)
```

    ## [1] 857
