# Database design

## teams

| Column | Type | Notes |
|---|---|---|
| team_id | TEXT | Primary key, e.g. SYD |
| name | TEXT | Official club name |
| state | TEXT | e.g. NSW |

## team_aliases

| Column | Type | Notes |
|---|---|---|
| alias | TEXT | Primary key, e.g. "Sydney Swans" |
| team_id | TEXT | e.g. SYD |

## venues

| Column | Type | Notes |
|---|---|---|
| venue | TEXT | Primary key, e.g. "SCG" |
| state | TEXT | e.g. NSW |

## venue_aliases

| Column | Type | Notes |
|---|---|---|
| alias | TEXT | Primary key, e.g. Marvel Stadium |
| venue | TEXT | e.g. Docklands |

## sources

| Column | Type | Notes |
|---|---|---|
| source_id | INTEGER | Primary key, e.g. 1, Squiggle has their own numbered system which I will use |
| source_name | TEXT | e.g. Squiggle |

## games

| Column | Type | Notes |
|---|---|---|
| game_id | INTEGER | Primary key (plus UNIQUE(date, home_id)) |
| season | INTEGER | e.g. 2026 |
| round | TEXT | e.g. "Opening Round", "Round 1", "Elimination Final" |
| round_number | INTEGER | Used to track round number value as round as TEXT won't sort properly |
| game_date | TEXT | YYYY-MM-DD e.g. "2026-09-15" |
| venue | TEXT | Links to venues table |
| home_id | TEXT | team_id of home team e.g. "SYD" |
| away_id | TEXT | team_id of away team e.g. "RIC" |
| home_score | INTEGER | Integer value of the home team's final score e.g. 95 |
| away_score | INTEGER | Integer value of the away team's final score e.g. 64 |
| is_final | INTEGER | 0 if the match is a regular home and away game, 1 if the match is a final |

## tips

| Column | Type | Notes |
|---|---|---|
| game_id | INTEGER | Composite key with `source_id` |
| source_id | INTEGER | Composite key with `game_id` |
| home_prob | REAL | Value from 0 to 1 which represents tips.csv hconfidence/100 |
| margin | REAL | source_id's tipping model's predicted margin of victory from the home team's perspective e.g. margin = -50, home team loses by 50 points |

## odds

| Column | Type | Notes |
|---|---|---|
| game_id | INTEGER | Primary key |
| home_odds_open | REAL | Decimal odds of home team when betting opens |
| away_odds_open | REAL | Decimal odds of away team when betting opens |
| home_odds_close | REAL | Decimal odds of home team when betting closes |
| away_odds_close | REAL | Decimal odds of away team when betting closes |

## team_games

| Column | Type | Notes |
|---|---|---|
| game_id | INTEGER | Composite key with `team_id` |
| game_date | TEXT | YYYY-MM-DD e.g. "2026-09-15" |
| season | INTEGER | e.g. 2026 |
| team_id | TEXT | Composite key with `game_id` e.g. "STK" |
| opp_id | TEXT | e.g. "SYD" |
| is_home | INTEGER | 1 if team_id is the home team, 0 if team_id is the away team |
| score_for | INTEGER | e.g. 95 |
| score_against | INTEGER | e.g. 65 |
| margin | INTEGER | e.g. 95 - 65 = 30 |
| won | REAL | 1 for win, 0 for loss, 0.5 for draw |

# Keys

| Table | Primary Key | Links to |
|---|---|---|
| teams | `team_id` | |
| team_aliases | `alias` | `team_id` → teams |
| venues | `venue` | |
| venue_aliases | `alias` | `venue` → venues |
| sources | `source_id` (Squiggle ID) | |
| games | `game_id`, plus `UNIQUE (date, home_id)` | home/away IDs → teams, venue → venues |
| tips | `(game_id, source_id)` | game_id → games, source_id → sources |
| odds | `game_id` | game_id → games |