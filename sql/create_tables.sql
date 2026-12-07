PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS glm_predictions;
DROP TABLE IF EXISTS elo_predictions;
DROP TABLE IF EXISTS head_to_head;
DROP TABLE IF EXISTS game_features;
DROP TABLE IF EXISTS travel;
DROP TABLE IF EXISTS rolling_form;
DROP TABLE IF EXISTS team_rest;
DROP TABLE IF EXISTS team_games;
DROP TABLE IF EXISTS tips;
DROP TABLE IF EXISTS odds;
DROP TABLE IF EXISTS games;
DROP TABLE IF EXISTS sources;
DROP TABLE IF EXISTS venue_aliases;
DROP TABLE IF EXISTS venues;
DROP TABLE IF EXISTS team_aliases;
DROP TABLE IF EXISTS teams;

CREATE TABLE teams (
    team_id TEXT PRIMARY KEY,
    name TEXT,
    state TEXT
);
INSERT INTO teams (team_id, name, state) VALUES
    ('ADL', 'Adelaide Crows', 'South Australia'),
    ('BRI', 'Brisbane Lions', 'Queensland'),
    ('CAR', 'Carlton Blues', 'Victoria'),
    ('COL', 'Collingwood Magpies', 'Victoria'),
    ('ESS', 'Essendon Bombers', 'Victoria'),
    ('FRE', 'Fremantle Dockers', 'Western Australia'),
    ('GEE', 'Geelong Cats', 'Victoria'),
    ('GCS', 'Gold Coast Suns', 'Queensland'),
    ('GWS', 'Greater Western Sydney Giants', 'New South Wales'),
    ('HAW', 'Hawthorn Hawks', 'Victoria'),
    ('MEL', 'Melbourne Demons', 'Victoria'),
    ('NTH', 'North Melbourne Kangaroos', 'Victoria'),
    ('PTA', 'Port Adelaide Power', 'South Australia'),
    ('RIC', 'Richmond Tigers', 'Victoria'),
    ('STK', 'St Kilda Saints', 'Victoria'),
    ('SYD', 'Sydney Swans', 'New South Wales'),
    ('WCE', 'West Coast Eagles', 'Western Australia'),
    ('WBD', 'Western Bulldogs', 'Victoria');

CREATE TABLE team_aliases (
    alias TEXT PRIMARY KEY,
    team_id TEXT NOT NULL REFERENCES teams(team_id)
);

INSERT INTO team_aliases (alias, team_id) VALUES 
    ('Adelaide', 'ADL'),
    ('Adelaide Crows', 'ADL'),
    ('Brisbane', 'BRI'),
    ('Brisbane Lions', 'BRI'),
    ('Carlton', 'CAR'),
    ('Collingwood', 'COL'),
    ('Essendon', 'ESS'),
    ('Fremantle', 'FRE'),
    ('Geelong', 'GEE'),
    ('Geelong Cats', 'GEE'),
    ('Gold Coast', 'GCS'),
    ('Gold Coast SUNS', 'GCS'),
    ('GWS Giants', 'GWS'),
    ('GWS GIANTS', 'GWS'),
    ('Greater Western Sydney', 'GWS'),
    ('Hawthorn', 'HAW'),
    ('Melbourne', 'MEL'),
    ('North Melbourne', 'NTH'),
    ('Port Adelaide', 'PTA'),
    ('Richmond', 'RIC'),
    ('St Kilda', 'STK'),
    ('Sydney', 'SYD'),
    ('Sydney Swans', 'SYD'),
    ('West Coast', 'WCE'),
    ('West Coast Eagles', 'WCE'),
    ('Western Bulldogs', 'WBD');

CREATE TABLE venues (
    venue TEXT PRIMARY KEY,
    state TEXT
);

INSERT INTO venues (venue, state) VALUES
    ('Adelaide Oval', 'South Australia'),
    ('Barossa Park', 'South Australia'),
    ('Bellerive Oval', 'Tasmania'),
    ('Blacktown', 'New South Wales'),
    ('Carrara', 'Queensland'),
    ('Cazaly''s Stadium', 'Queensland'),
    ('Docklands', 'Victoria'),
    ('Eureka Stadium', 'Victoria'),
    ('Football Park', 'South Australia'),
    ('Gabba', 'Queensland'),
    ('Hands Oval', 'Western Australia'),
    ('Jiangwan Stadium', 'China'),
    ('Kardinia Park', 'Victoria'),
    ('Manuka Oval', 'Australian Capital Territory'),
    ('Marrara Oval', 'Northern Territory'),
    ('MCG', 'Victoria'),
    ('Mt Barker', 'South Australia'),
    ('Norwood Oval', 'South Australia'),
    ('Perth Stadium', 'Western Australia'),
    ('Riverway Stadium', 'Queensland'),
    ('SCG', 'New South Wales'),
    ('Stadium Australia', 'New South Wales'),
    ('Subiaco', 'Western Australia'),
    ('Sydney Showground', 'New South Wales'),
    ('Traeger Park', 'Northern Territory'),
    ('Wellington', 'New Zealand'),
    ('York Park', 'Tasmania');

CREATE TABLE venue_aliases (
    alias TEXT PRIMARY KEY,
    venue TEXT NOT NULL REFERENCES venues(venue)
);

INSERT INTO venue_aliases (alias, venue) VALUES
    ('Adelaide Oval', 'Adelaide Oval'),
    ('Barossa Park', 'Barossa Park'),
    ('Bellerive Oval', 'Bellerive Oval'),
    ('Ninja Stadium', 'Bellerive Oval'),
    ('Carrara', 'Carrara'),
    ('People First Stadium', 'Carrara'),
    ('Cazaly''s Stadium', 'Cazaly''s Stadium'),
    ('Cazalys Stadium', 'Cazaly''s Stadium'),
    ('Cazaly’s Stadium', 'Cazaly''s Stadium'),
    ('Docklands', 'Docklands'),
    ('Marvel Stadium', 'Docklands'),
    ('Marvl', 'Docklands'),
    ('Eureka Stadium', 'Eureka Stadium'),
    ('Mars Stadium', 'Eureka Stadium'),
    ('Gabba', 'Gabba'),
    ('Hands Oval', 'Hands Oval'),
    ('Jiangwan Stadium', 'Jiangwan Stadium'),
    ('Adelaide Arena at Jiangwan Stadium', 'Jiangwan Stadium'),
    ('Jiangwan Sports Centre', 'Jiangwan Stadium'),
    ('Kardinia Park', 'Kardinia Park'),
    ('GMHBA Stadium', 'Kardinia Park'),
    ('Manuka Oval', 'Manuka Oval'),
    ('Corroboree Group Oval Manuka', 'Manuka Oval'),
    ('UNSW Canberra Oval', 'Manuka Oval'),
    ('Marrara Oval', 'Marrara Oval'),
    ('TIO Stadium', 'Marrara Oval'),
    ('MCG', 'MCG'),
    ('M.C.G.', 'MCG'),
    ('Mt Barker', 'Mt Barker'),
    ('Adelaide Hills', 'Mt Barker'),
    ('Norwood Oval', 'Norwood Oval'),
    ('Perth Stadium', 'Perth Stadium'),
    ('Optus Stadium', 'Perth Stadium'),
    ('Riverway Stadium', 'Riverway Stadium'),
    ('SCG', 'SCG'),
    ('S.C.G.', 'SCG'),
    ('Stadium Australia', 'Stadium Australia'),
    ('ANZ Stadium', 'Stadium Australia'),
    ('Accor Stadium', 'Stadium Australia'),
    ('Subiaco', 'Subiaco'),
    ('Domain Stadium', 'Subiaco'),
    ('Sydney Showground', 'Sydney Showground'),
    ('ENGIE Stadium', 'Sydney Showground'),
    ('Traeger Park', 'Traeger Park'),
    ('TIO Traeger Park', 'Traeger Park'),
    ('Wellington', 'Wellington'),
    ('Westpac Stadium', 'Wellington'),
    ('York Park', 'York Park'),
    ('UTAS Stadium', 'York Park'),
    ('University of Tasmania Stadium', 'York Park'),
    -- Older venues that only appear in raw_odds
    ('AAMI Stadium', 'Football Park'),
    ('Blacktown Park', 'Blacktown');

CREATE TABLE sources (
    source_id INTEGER PRIMARY KEY,
    source_name TEXT
);

INSERT INTO sources (source_id, source_name)
SELECT sourceid, MAX(source)
FROM raw_tips
GROUP BY sourceid;

CREATE TABLE games (
    game_id INTEGER PRIMARY KEY,
    season INTEGER,
    round TEXT,
    round_number INTEGER,
    game_date TEXT,
    venue TEXT NOT NULL REFERENCES venues(venue),
    home_id TEXT NOT NULL REFERENCES teams(team_id),
    away_id TEXT NOT NULL REFERENCES teams(team_id),
    home_score INTEGER,
    away_score INTEGER,
    is_final INTEGER,
    UNIQUE (game_date, home_id)
);

INSERT INTO games (season, round, round_number, game_date, venue, home_id, away_id, home_score, away_score, is_final)
SELECT 
    r."round.year" AS season,
    r."round.name" AS round,
    r."round.roundNumber" AS round_number,
    date(r."match.venueLocalStartTime") AS game_date,
    va.venue AS venue,
    ht.team_id AS home_id,
    at.team_id AS away_id,
    r."homeTeamScore.matchScore.totalScore" AS home_score,
    r."awayTeamScore.matchScore.totalScore" AS away_score,
    CASE WHEN r."round.name" LIKE '%Final%' THEN 1 ELSE 0 END AS is_final
FROM raw_results AS r
INNER JOIN team_aliases AS ht ON r."match.homeTeam.name" = ht.alias
INNER JOIN team_aliases AS at ON r."match.awayTeam.name" = at.alias
INNER JOIN venue_aliases AS va ON r."venue.name" = va.alias
ORDER BY game_date;

CREATE TABLE tips (
    game_id INTEGER NOT NULL REFERENCES games(game_id),
    source_id INTEGER NOT NULL REFERENCES sources(source_id),
    home_prob REAL,
    margin REAL,
    PRIMARY KEY (game_id, source_id)
);

INSERT INTO tips (game_id, source_id, home_prob, margin)
SELECT 
    g.game_id,
    t."sourceid" AS source_id,
    t."hconfidence"/100.0 AS home_prob,
    CASE WHEN t."tip" = t."hteam" THEN t."margin"
         WHEN t."tip" = t."ateam" THEN -t."margin" 
        END AS margin
FROM raw_tips AS t
INNER JOIN team_aliases AS ht ON t."hteam" = ht.alias
INNER JOIN games AS g ON g.game_date = date(t.date) AND g.home_id = ht.team_id
ORDER BY g.game_id, t."sourceid";

CREATE TABLE odds (
    game_id INTEGER PRIMARY KEY REFERENCES games(game_id),
    home_odds_open REAL,
    away_odds_open REAL,
    home_odds_close REAL,
    away_odds_close REAL
);

INSERT INTO odds (game_id, home_odds_open, away_odds_open, home_odds_close, away_odds_close)
SELECT
    g.game_id,
    o."Home Odds Open" AS home_odds_open,
    o."Away Odds Open" AS away_odds_open,
    o."Home Odds Close" AS home_odds_close,
    o."Away Odds Close" AS away_odds_close
FROM raw_odds AS o
INNER JOIN team_aliases AS ht ON o."Home Team" = ht.alias
INNER JOIN team_aliases AS at ON o."Away Team" = at.alias
INNER JOIN games AS g ON g.game_date BETWEEN date(o."Date", '-1 day') AND date(o."Date", '+1 day')
    AND ((g.home_id = ht.team_id AND g.away_id = at.team_id)
    OR (g.home_id = at.team_id AND g.away_id = ht.team_id))
ORDER BY g.game_id;

CREATE TABLE team_games (
    game_id INTEGER NOT NULL REFERENCES games(game_id),
    game_date TEXT NOT NULL,
    season INTEGER NOT NULL,
    team_id TEXT NOT NULL REFERENCES teams(team_id),
    opp_id TEXT NOT NULL REFERENCES teams(team_id),
    is_home INTEGER NOT NULL,
    score_for INTEGER,
    score_against INTEGER,
    margin INTEGER,
    won REAL, -- 1 if team won, 0 if lost, 0.5 if draw
    PRIMARY KEY (game_id, team_id)
);

INSERT INTO team_games (game_id, game_date, season, team_id, opp_id, is_home, score_for, score_against, margin, won)
SELECT
    g.game_id,
    g.game_date,
    g.season,
    g.home_id,
    g.away_id,
    1,
    g.home_score,
    g.away_score,
    g.home_score - g.away_score,
    CASE
        WHEN g.home_score IS NULL OR g.away_score IS NULL THEN NULL
        WHEN g.home_score > g.away_score THEN 1.0
        WHEN g.home_score = g.away_score THEN 0.5
        ELSE 0.0
    END
FROM games AS g WHERE g.game_id != 116 -- cancelled 2015 game

UNION ALL

SELECT
    g.game_id,
    g.game_date,
    g.season,
    g.away_id,
    g.home_id,
    0,
    g.away_score,
    g.home_score,
    g.away_score - g.home_score,
    CASE
        WHEN g.home_score IS NULL OR g.away_score IS NULL THEN NULL
        WHEN g.away_score > g.home_score THEN 1.0
        WHEN g.away_score = g.home_score THEN 0.5
        ELSE 0.0
    END
FROM games AS g 
WHERE g.game_id != 116; -- cancelled 2015 game

CREATE TABLE team_rest (
    game_id INTEGER NOT NULL,
    team_id TEXT NOT NULL,
    rest_days INTEGER,
    PRIMARY KEY (game_id, team_id),
    FOREIGN KEY (game_id, team_id) REFERENCES team_games (game_id, team_id)
);

INSERT INTO team_rest (game_id, team_id, rest_days)
SELECT
    game_id,
    team_id,
    CAST(julianday(game_date) - julianday(previous_game_date) AS INTEGER)
FROM (
    SELECT
        game_id,
        team_id,
        game_date,
        LAG(game_date) OVER (
            PARTITION BY team_id, season
            ORDER BY game_date, game_id
        ) AS previous_game_date
    FROM team_games
);

CREATE TABLE rolling_form (
    game_id INTEGER NOT NULL,
    team_id TEXT NOT NULL,
    avg_margin REAL,
    winrate REAL,
    PRIMARY KEY (game_id, team_id),
    FOREIGN KEY (game_id, team_id) REFERENCES team_games (game_id, team_id)
);

INSERT INTO rolling_form (game_id, team_id, avg_margin, winrate)
SELECT game_id, team_id, avg_margin, winrate
FROM (
    SELECT
        game_id,
        team_id,
        AVG(margin) OVER (
            PARTITION BY team_id
            ORDER BY game_date, game_id
            ROWS BETWEEN 5 PRECEDING AND 1 PRECEDING
        ) AS avg_margin,
        AVG(won) OVER (
            PARTITION BY team_id
            ORDER BY game_date, game_id
            ROWS BETWEEN 5 PRECEDING AND 1 PRECEDING
        ) AS winrate
    FROM team_games
);

CREATE TABLE travel (
    game_id INTEGER NOT NULL,
    team_id TEXT NOT NULL,
    is_interstate INTEGER NOT NULL CHECK (is_interstate IN (0, 1)),
    PRIMARY KEY (game_id, team_id),
    FOREIGN KEY (game_id, team_id) REFERENCES team_games (game_id, team_id)
);

INSERT INTO travel (game_id, team_id, is_interstate)
SELECT
    tg.game_id,
    tg.team_id,
    CASE WHEN t.state = v.state THEN 0 ELSE 1 END
FROM team_games AS tg
INNER JOIN teams AS t ON tg.team_id = t.team_id
INNER JOIN games AS g ON tg.game_id = g.game_id
INNER JOIN venues AS v ON g.venue = v.venue;

CREATE TABLE game_features (
    game_id INTEGER PRIMARY KEY REFERENCES games(game_id),
    season INTEGER NOT NULL,
    home_avg_margin REAL,
    away_avg_margin REAL,
    avg_margin_diff REAL,
    home_winrate REAL,
    away_winrate REAL,
    winrate_diff REAL,
    home_rest_days INTEGER,
    away_rest_days INTEGER,
    rest_days_diff INTEGER,
    home_is_interstate INTEGER NOT NULL,
    away_is_interstate INTEGER NOT NULL,
    interstate_diff INTEGER,
    home_win REAL,
    home_margin INTEGER
);

INSERT INTO game_features (
    game_id, season,
    home_avg_margin, away_avg_margin, avg_margin_diff,
    home_winrate, away_winrate, winrate_diff,
    home_rest_days, away_rest_days, rest_days_diff,
    home_is_interstate, away_is_interstate, interstate_diff,
    home_win, home_margin
)
SELECT
    h.game_id,
    g.season,
    hf.avg_margin,
    af.avg_margin,
    hf.avg_margin - af.avg_margin,
    hf.winrate,
    af.winrate,
    hf.winrate - af.winrate,
    hr.rest_days,
    ar.rest_days,
    hr.rest_days - ar.rest_days,
    ht.is_interstate,
    at.is_interstate,
    ht.is_interstate - at.is_interstate,
    h.won,
    h.margin
FROM team_games AS h
INNER JOIN team_games AS a
    ON a.game_id = h.game_id
   AND a.is_home = 0
INNER JOIN games AS g ON g.game_id = h.game_id
LEFT JOIN rolling_form AS hf
    ON hf.game_id = h.game_id AND hf.team_id = h.team_id
LEFT JOIN rolling_form AS af
    ON af.game_id = a.game_id AND af.team_id = a.team_id
LEFT JOIN team_rest AS hr
    ON hr.game_id = h.game_id AND hr.team_id = h.team_id
LEFT JOIN team_rest AS ar
    ON ar.game_id = a.game_id AND ar.team_id = a.team_id
LEFT JOIN travel AS ht
    ON ht.game_id = h.game_id AND ht.team_id = h.team_id
LEFT JOIN travel AS at
    ON at.game_id = a.game_id AND at.team_id = a.team_id
WHERE h.is_home = 1;

CREATE TABLE head_to_head (
    game_id INTEGER PRIMARY KEY REFERENCES games(game_id),
    h2h_wins INTEGER NOT NULL,
    h2h_losses INTEGER NOT NULL,
    h2h_draws INTEGER NOT NULL,
    h2h_winrate REAL
);

WITH meetings AS (
    SELECT
        h.game_id,
        h.game_date,
        h.team_id AS home_team_id,
        a.team_id AS away_team_id,
        CASE WHEN h.team_id < a.team_id THEN h.team_id ELSE a.team_id END AS team_1,
        CASE WHEN h.team_id < a.team_id THEN a.team_id ELSE h.team_id END AS team_2,
        CASE WHEN h.team_id < a.team_id THEN h.won ELSE a.won END AS team_1_result
    FROM team_games AS h
    INNER JOIN team_games AS a
        ON a.game_id = h.game_id
       AND a.is_home = 0
    WHERE h.is_home = 1
),
pair_history AS (
    SELECT
        *,
        COALESCE(SUM(CASE WHEN team_1_result = 1 THEN 1 ELSE 0 END) OVER pair_window, 0)
            AS team_1_wins,
        COALESCE(SUM(CASE WHEN team_1_result = 0 THEN 1 ELSE 0 END) OVER pair_window, 0)
            AS team_1_losses,
        COALESCE(SUM(CASE WHEN team_1_result = 0.5 THEN 1 ELSE 0 END) OVER pair_window, 0)
            AS team_1_draws
    FROM meetings
    WINDOW pair_window AS (
        PARTITION BY team_1, team_2
        ORDER BY game_date, game_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    )
),
home_record AS (
    SELECT
        game_id,
        CASE WHEN home_team_id = team_1 THEN team_1_wins ELSE team_1_losses END AS h2h_wins,
        CASE WHEN home_team_id = team_1 THEN team_1_losses ELSE team_1_wins END AS h2h_losses,
        team_1_draws AS h2h_draws
    FROM pair_history
)
INSERT INTO head_to_head (game_id, h2h_wins, h2h_losses, h2h_draws, h2h_winrate)
SELECT
    game_id,
    h2h_wins,
    h2h_losses,
    h2h_draws,
    1.0 * (h2h_wins + 0.5 * h2h_draws)
        / NULLIF(h2h_wins + h2h_losses + h2h_draws, 0)
FROM home_record;