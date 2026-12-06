SELECT check_name, actual, expected,
       CASE WHEN actual = expected THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'games row count' AS check_name,
           (SELECT COUNT(*) FROM games) AS actual,
           2477 AS expected

    UNION ALL

    SELECT 'unmatched home teams in raw_results',
           (SELECT COUNT(*)
            FROM raw_results AS r
            LEFT JOIN team_aliases AS a ON r."match.homeTeam.name" = a.alias
            WHERE a.alias IS NULL),
           0

    UNION ALL

    SELECT 'games without odds',
           (SELECT COUNT(*) FROM games
            WHERE game_id NOT IN (SELECT game_id FROM odds)),
           1

    UNION ALL

    SELECT 'margin sign mismatches',
           (SELECT COUNT(*) FROM tips
            WHERE (home_prob > 0.5 AND margin < 0)
               OR (home_prob < 0.5 AND margin > 0)),
           52 -- It is expected to be 52 as of 14-11-2026. A small value is expected and is within acceptable limits.
    
    UNION ALL

    SELECT 'unmatched away teams in raw_results',
           (SELECT COUNT(*)
            FROM raw_results AS r
            LEFT JOIN team_aliases AS a ON r."match.awayTeam.name" = a.alias
            WHERE a.alias IS NULL),
           0
    
    UNION ALL

    SELECT 'unmatched venues in raw_results',
           (SELECT COUNT(*)
            FROM raw_results AS r
            LEFT JOIN venue_aliases AS v ON r."venue.name" = v.alias
            WHERE v.alias IS NULL),
           0
    
    UNION ALL

    SELECT 'unmatched home teams in raw_tips',
           (SELECT COUNT(*)
            FROM raw_tips AS t
            LEFT JOIN team_aliases AS a ON t."hteam" = a.alias
            WHERE a.alias IS NULL),
           0
    
    UNION ALL

    SELECT 'unmatched away teams in raw_tips',
           (SELECT COUNT(*)
            FROM raw_tips AS t
            LEFT JOIN team_aliases AS a ON t."ateam" = a.alias
            WHERE a.alias IS NULL),
           0

    UNION ALL

    SELECT 'unmatched home teams in raw_odds',
           (SELECT COUNT(*)
            FROM raw_odds AS o
            LEFT JOIN team_aliases AS a ON o."Home Team" = a.alias
            WHERE a.alias IS NULL),
           0
    
    UNION ALL

    SELECT 'unmatched away teams in raw_odds',
           (SELECT COUNT(*)
            FROM raw_odds AS o
            LEFT JOIN team_aliases AS a ON o."Away Team" = a.alias
            WHERE a.alias IS NULL),
           0

    UNION ALL

    SELECT 'games with missing home or away scores',
           (SELECT COUNT(*) FROM games
            WHERE home_score IS NULL OR away_score IS NULL),
           0
    
    UNION ALL

    SELECT 'games with missing venue',
           (SELECT COUNT(*) FROM games
            WHERE venue IS NULL),
           0
    
    UNION ALL

    SELECT 'raw tips that did not match a game',
            (SELECT COUNT(*) FROM raw_tips) - (SELECT COUNT(*) FROM tips),
            0
    
    UNION ALL

    SELECT 'home_prob outside 0-1 range',
           (SELECT COUNT(*) FROM tips
            WHERE home_prob < 0 OR home_prob > 1),
           0

    UNION ALL

    SELECT 'tips at exactly 0.5 home_prob',
           (SELECT COUNT(*) FROM tips
            WHERE home_prob = 0.5),
           244 -- replace with the count returned, this is just to check for changes in the data. The return is 244 as of 14-11-2026
    
    UNION ALL

    SELECT 'odds of 1 or below',
            (SELECT COUNT(*) FROM odds
            WHERE home_odds_open < 1 OR away_odds_open < 1
               OR home_odds_close < 1 OR away_odds_close < 1),
            0

    UNION ALL

    SELECT 'team_games count is equal to double games count',
              (SELECT COUNT(*) FROM team_games),
              2 * (SELECT COUNT(*) FROM games WHERE game_id != 116)

    UNION ALL

    SELECT 'team_rest row count',
           (SELECT COUNT(*) FROM team_rest),
           (SELECT COUNT(*) FROM team_games)

    UNION ALL

    SELECT 'rolling_form row count',
           (SELECT COUNT(*) FROM rolling_form),
           (SELECT COUNT(*) FROM team_games)

    UNION ALL

    SELECT 'travel row count',
           (SELECT COUNT(*) FROM travel),
           (SELECT COUNT(*) FROM team_games)

    UNION ALL

    SELECT 'game_features row count',
           (SELECT COUNT(*) FROM game_features),
           (SELECT COUNT(*) FROM team_games WHERE is_home = 1)

    UNION ALL

    SELECT 'head_to_head row count',
           (SELECT COUNT(*) FROM head_to_head),
           (SELECT COUNT(*) FROM team_games WHERE is_home = 1)

    UNION ALL

    SELECT 'negative rest days',
           (SELECT COUNT(*) FROM team_rest WHERE rest_days < 0),
           0

    UNION ALL

    SELECT 'rolling winrate outside 0-1 range',
           (SELECT COUNT(*) FROM rolling_form WHERE winrate < 0 OR winrate > 1),
           0

    UNION ALL

    SELECT 'travel state mismatches',
           (SELECT COUNT(*)
            FROM travel AS tr
            INNER JOIN team_games AS tg
              ON tr.game_id = tg.game_id AND tr.team_id = tg.team_id
            INNER JOIN teams AS t ON tg.team_id = t.team_id
            INNER JOIN games AS g ON tg.game_id = g.game_id
            INNER JOIN venues AS v ON g.venue = v.venue
            WHERE tr.is_interstate !=
                  CASE WHEN t.state = v.state THEN 0 ELSE 1 END),
           0

    UNION ALL

    SELECT 'game_features target mismatches',
           (SELECT COUNT(*)
            FROM game_features AS gf
            INNER JOIN team_games AS h
              ON gf.game_id = h.game_id AND h.is_home = 1
            WHERE gf.home_win IS NOT h.won
               OR gf.home_margin IS NOT h.margin),
           0

    UNION ALL

    SELECT 'head-to-head winrate outside 0-1 range',
           (SELECT COUNT(*)
            FROM head_to_head
            WHERE h2h_winrate < 0 OR h2h_winrate > 1),
           0
);

-- GAMES PER SEASON
SELECT season, COUNT(*) AS games FROM games GROUP BY season;

-- FINALS PER SEASON
SELECT season, SUM(is_final) AS finals FROM games GROUP BY season;

-- The cancelled 2015 game
SELECT * FROM games WHERE game_id = 116;