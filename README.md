# Predicting AFL Results with Elo and Logistic Regression

How well can an Elo rating and a logistic regression tip AFL games, compared with the bookmakers and the public models on [Squiggle](https://squiggle.com.au)?

The project builds an AFL match database from three separate sources, engineers pre-game features in SQL, fits an Elo rating model in Python and a logistic regression model in R, and scores both against bookmakers' closing odds and 17 Squiggle models on the 2023-2026 seasons.

![Bits vs accuracy by source, 2023–2026](reports/figures/bits_vs_accuracy.png)

## Key findings

- **Elo baseline.** Tuned on 2017–2022, the Elo model tipped 68.0% of 2023–2026 games correctly, with a Brier score of 0.197 and 139.4 bits.
- **Adding features helped, slightly.** A logistic regression combining Elo with recent scoring margin and interstate travel beat Elo on every metric over the same 857 test games (Brier 0.1989 → 0.1979, bits 140.2 → 145.4), and in three of the four test seasons.
- **Most features added nothing.** Rest days, head-to-head record and recent win rate did not improve on Elo. Recent *margin* did, most likely because Elo only uses wins and losses and ignores how big the win was.
- **The bookmakers are expectedly difficult to beat** Closing odds scored 168.8 bits against the logistic regression's 145.4, ranking 1st of 21 sources on Brier score.

## Data

| Source | What | Seasons | How |
|---|---|---|---|
| AFL website | Match results, venues, start times | 2015–2026 | [fitzRoy](https://jimmyday12.github.io/fitzRoy/) `fetch_results()` |
| [Squiggle API](https://api.squiggle.com.au) | Win probabilities and margins from public computer models | 2017–2026 | [fitzRoy](https://jimmyday12.github.io/fitzRoy/) `fetch_squiggle_data("tips")` |
| [AusSportsBetting](https://www.aussportsbetting.com/data/) | Opening and closing head-to-head odds | 2015–2026 used | Manual download (`afl.xlsx`) |

- **Seasons.** AFL.com.au data dates back to 2012. Squiggle data only begins in 2017. 2017-2026 is the analysis period, while seasons 2015 and 2016 are kept so Elo ratings and rolling form are meaningful from the first analysed game.
- **Odds source.** fitzRoy's Footywire odds stop after 2020, so the AusSportsBetting spreadsheet is used instead.
- **Main cleaning issues** (full log in [`notes.md`](notes.md)):
    - Team and venue names differ between sources and over time (e.g. *Marvel Stadium*, *Docklands* and a typo, *Marvl*). Alias tables map every spelling to one standard name.
    - The odds spreadsheet lists the 2015 Grand Final with home and away reversed, and the 2026 wildcard final one day late. The odds join therefore matches either team order and allows ±1 day.
    - Adelaide vs Geelong, Round 14 2015, was cancelled and is excluded from all modelling.
    - Two games have favourite odds of exactly 1.0, most likely rounded from 1.01. They are kept; removing the bookmaker margin keeps their implied probability below 1.

## Method

### 1. Database (SQLite)

Raw CSVs and the odds spreadsheet are loaded into staging tables, then cleaned into a relational schema ([`docs/schema.md`](docs/schema.md)):

- `teams`, `venues` and their alias tables (lookups, with state for travel calculations)
- `games` (one row per match), `tips` (one row per model per match), `odds` (one row per match)
- Primary and foreign keys and a `UNIQUE (game_date, home_id)` constraint catch duplicates and unmatched names at build time.
- [`sql/checks.sql`](sql/checks.sql) runs a PASS/FAIL summary of row counts, unmatched names, missing values and value ranges after every build.

### 2. Features

Every feature uses information only available before the match:

| Feature | Definition |
|---|---|
| Rest days | Days since the team's previous game (`LAG`); missing for each team's first game of a season |
| Recent form | Average margin and win rate over the previous 5 games (`ROWS BETWEEN 5 PRECEDING AND 1 PRECEDING`), carried across seasons |
| Interstate travel | 1 if the venue is in a different state from the team's home state |
| Head-to-head | The home team's record against this opponent in all previous meetings since 2015 |

### 3. Elo ratings (Python)

Every team starts at 1500 rating. Before each game, the home team's win probability is:
$$E_{home} = \frac{1}{1 + 10^{-(R_{home} + HGA - R_{away})/400}}$$

After the game, both ratings move by $K \times (\text{result} - E_{home})$ in opposite directions. At the start of each season (due to drafts, trades, preseason training), ratings are pulled toward the average: $R_{new} = 1500 + (1 - C)(R_{old} - 1500)$.

The three variables: `K`, `HGA`, and `C` were tuned by grid search on seasons 2017-2022, seeing which combination resulted in the minimum Brier score. K from 10 to 70, HGA from 0 to 100, C from 0.1 to 0.5:

| Setting | Meaning | Chosen value |
|---|---|---|
| K | How far one result moves a rating | 40 |
| HGA | Home-ground advantage, in rating points | 50 |
| C | Share of each team's distance from 1500 removed over the off-season | 0.4 |

### 4. Logistic Regression (R)

A binomial GLM predicts a home win from Elo's pre-game rating difference plus the SQL features ([`R/glm.md`](R/glm.md)). Draws are removed because a binomials logistic regression model requires a win/loss outcome. Missing rest days (at the beginning of the first season) are filled with the 2017-2020 median.

| Set | Seasons | Games | Use |
|---|---|---|---|
| Train | 2017–2020 | 777 | Fit candidate models |
| Validation | 2021–2022 | 410 | Choose features |
| Test | 2023–2026 | 857 | Final score, used once |

Each feature was first added to Elo on its own and scored on the validation seasons:

| Model | Validation Brier |
|---|---|
| Elo difference only | 0.2112 |
| + recent average margin | **0.2083** |
| + interstate travel | **0.2101** |
| + head-to-head win rate | 0.2113 |
| + rest days | 0.2113 |
| + recent win rate | 0.2114 |
| + average margin + interstate travel | **0.2072** |

The final model, `home_win ~ elo_diff + avg_margin_diff + interstate_diff`, was refitted on 2017–2022 (1,187 games):

| Term | Estimate | p-value | Interpretation |
|---|---|---|---|
| Elo difference | 0.00483 | < 0.001 | Each 100 Elo points ahead multiplies the home team's odds of winning by about 1.62 |
| Recent average margin difference | 0.00947 | 0.002 | Each 10 points of better recent average margin multiplies the odds by about 1.10 |
| Interstate travel difference | −0.249 | 0.035 | An interstate trip for the away team multiplies the home team's odds by about 1.28; one for the home team multiplies them by about 0.78 |

### 5. Evaluation

All sources are scored with the same functions ([`src/metrics.py`](src/metrics.py)) on the same games.

- **Accuracy:** share of games where the team given more than 50% won (draws and 50/50 calls count as half).
- **Brier score:** average of (probability − result)². **Lower is better.** Always saying 50% scores about 0.25.
- **Bits:** Squiggle's measure. Each game scores 1 + log₂(probability given to the actual result), so a confident correct call scores close to +1, a 50/50 call scores 0, and a confident miss scores well below 0. Totalled over a season. **Higher is better.**

Brier and bits reward well-calibrated probabilities, not just picking winners, so they are the main measures here.

Bookmaker probabilities come from closing odds with the margin removed: p_home = (1/home odds) ÷ (1/home odds + 1/away odds).

## Results

### All sources, 2023–2026 (857 games, draws excluded)

| Rank | Source | Accuracy | Brier | Bits |
|---|---|---|---|---|
| 1 | Bookmakers (closing odds) | 70.07% | 0.19 | 168.8 |
| 7 | Squiggle model average | 69.89% | 0.192 | 161.2 |
| 19 | **Logistic regression (this project)** | 68.6% | 0.1979 | 145.4 |
| 21 | **Elo (this project)** | 68.1% | 0.1989 | 140.2 |

![Brier score by source](reports/figures/model_comparison.png)

Only the 17 Squiggle models that tipped every test game are included, so every source is scored on exactly the same games.

### Elo vs logistic regression by season

| Season | Games | Elo Brier | GLM Brier |
|---|---|---|---|
| 2023 | 214 | 0.2099 | **0.2083** |
| 2024 | 213 | **0.2102** | 0.2108 |
| 2025 | 215 | 0.1905 | **0.1895** |
| 2026 | 215 | 0.1853 | **0.1833** |

### Elo by season, 2017–2026 (all games)

| Season | Set | Games | Accuracy | Brier | Bits |
|---|---|---|---|---|---|
| 2017 | Tune | 207 | 62.1% | 0.2205 | 16.5 |
| 2018 | Tune | 207 | 70.8% | 0.2006 | 30.8 |
| 2019 | Tune | 207 | 62.8% | 0.2243 | 16.5 |
| 2020 | Tune | 162 | 64.2% | 0.2122 | 17.3 |
| 2021 | Tune | 207 | 65.9% | 0.2243 | 13.2 |
| 2022 | Tune | 207 | 72.2% | 0.1956 | 34.0 |
| 2023 | Test | 216 | 66.7% | 0.2081 | 26.3 |
| 2024 | Test | 216 | 64.6% | 0.2074 | 27.5 |
| 2025 | Test | 216 | 69.2% | 0.1902 | 40.7 |
| 2026 | Test | 218 | 71.3% | 0.1828 | 44.9 |

## Limitations

- **Small test set.** Four seasons is about 860 games. The logistic regression's improvement over Elo is consistent but small, and has not been tested for statistical significance.
- **Draws are excluded.** Squiggle models with any missing test-season tips are also left out.
- **Travel is measured by state.** It treats a GWS home game in Canberra as interstate and ignores travel distance.
- **Elo uses wins and losses only.** Margin enters only through the logistic regression.
- **The odds spreadsheet is a manual download.**
- **2020 is included** despite shortened quarters and hub venues.

## Future work

- Compare Elo with **Glicko-2**, which models rating uncertainty, especially over the off-season.
- A **margin-based Elo**, so ratings learn from how much a team won by.
- **Player-level ratings from team lists**, so predictions react to selected teams and injuries.
- A **paper betting backtest** against the closing odds.
- **Bootstrap confidence intervals** for the differences between models.

## Reproducing the results

**Requirements**
- Python 3 with the packages in `requirements.txt`
- R with `fitzRoy`, `dplyr`, `DBI`, `RSQLite`, `rmarkdown` and `ggplot2`
- [pandoc](https://pandoc.org) for rendering R Markdown
- `sqlite3`

**Steps** (run from the repository root)

```bash
# 1. Python environment
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# 2. Results and tips
Rscript R/fetch_data.R      # This may take 30 seconds or so.

# 3. Odds: download afl.xlsx from https://www.aussportsbetting.com/data/ into data/raw/

# 4. Build and check the database
python src/build_db.py
sqlite3 -header -column data/afl.db < sql/checks.sql
```

5. Run `notebooks/elo.ipynb` (writes `elo_predictions`).
6. Render the logistic regression (writes `glm_predictions`):
   ```bash
   Rscript -e 'rmarkdown::render("R/glm.Rmd")'
   ```
7. Run `notebooks/comparison.ipynb` (tables and figures).

Run the steps in this order. Rebuilding the database in step 4 deletes the prediction tables created in steps 5 and 6.

## Repository structure

```
├── R/
│   ├── fetch_data.R        # download results and tips with fitzRoy
│   ├── glm.Rmd             # logistic regression
│   └── glm.md              # rendered version (readable on GitHub)
├── sql/
│   ├── create_tables.sql   # schema, cleaning and features
│   └── checks.sql          # PASS/FAIL data checks
├── src/
│   ├── build_db.py         # rebuild data/afl.db from raw files
│   └── metrics.py          # accuracy, Brier score, bits
├── notebooks/
│   ├── elo.ipynb           # Elo model and tuning
│   └── comparison.ipynb    # all sources compared
├── docs/
│   ├── notes.md            # data decisions and cleaning log
│   └── schema.md           # database design
├── reports/figures/        # charts used in this README
└── data/                   # raw and built data (not committed)
```

## Data sources and acknowledgements

- [fitzRoy](https://jimmyday12.github.io/fitzRoy/) by James Day and contributors, for AFL results and Squiggle access
- [Squiggle](https://squiggle.com.au) by Max Barry, for model tips
- [AusSportsBetting](https://www.aussportsbetting.com/data/), for historical odds
- Match data originates from the official [AFL website](https://www.afl.com.au)