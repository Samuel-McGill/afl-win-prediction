PRAGMA foreign_keys = ON;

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
    SELECT DISTINCT sourceid, source
    FROM raw_tips;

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
JOIN team_aliases AS ht ON r."match.homeTeam.name" = ht.alias
JOIN team_aliases AS at ON r."match.awayTeam.name" = at.alias
JOIN venue_aliases AS va ON r."venue.name" = va.alias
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
JOIN team_aliases AS ht ON t."hteam" = ht.alias
JOIN games AS g ON g.game_date = date(t.date) AND g.home_id = ht.team_id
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
JOIN team_aliases AS ht ON o."Home Team" = ht.alias
JOIN team_aliases AS at ON o."Away Team" = at.alias
JOIN games AS g ON g.game_date BETWEEN date(o."Date", '-1 day') AND date(o."Date", '+1 day')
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
FROM games AS g WHERE g.game_id != 116; -- cancelled 2015 game