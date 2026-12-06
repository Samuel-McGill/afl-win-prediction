# Function to add results column
import numpy as np

def results_column(df):
    conditions = [
        df['home_score'] > df['away_score'],
        df['home_score'] < df['away_score'],
    ]
    choices = [1.0, 0.0]

    df['result'] = np.select(conditions, choices, default=0.5)
    return df

# Brier score function
def brier(p, result):
    return np.mean((p - result) ** 2)

# Bits function
def bits(p, result):
    per_game = np.select(
        [result == 1.0, result == 0.0],
        [1 + np.log2(p), 1 + np.log2(1 - p)],
        default=1 + 0.5 * np.log2(p * (1 - p)),
    )
    return np.sum(per_game)

# Accuracy function
def accuracy(p, result):
    per_game = np.select(
        [(result == 0.5) | (p == 0.5),
         ((p > 0.5) & (result == 1.0)) | ((p < 0.5) & (result == 0.0))],
        [0.5, 1.0],
        default=0.0,
    )
    return np.mean(per_game)