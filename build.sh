#!/bin/bash
set -e

# Station list
STATIONS=("afrinet001" "afrinet002" "afrinet003" "afrinet004" "afrinet005" "afrinet006" "afrinet007")
BASE_URL="https://raw.githubusercontent.com/AfriNet-research/afrinet-data/main/data"
DB="afrinet.db"

# Install dependencies
pip install datasette csvs-to-sqlite --quiet

# Remove old DB
rm -f $DB

# Download each station CSV and load into SQLite
for STATION in "${STATIONS[@]}"; do
  URL="$BASE_URL/$STATION/daily_history.csv"
  FILE="/tmp/$STATION.csv"

  echo "Fetching $STATION..."
  curl -sf "$URL" -o "$FILE" || { echo "Skipping $STATION (not found)"; continue; }

  # Load into SQLite table named 'observations'
  csvs-to-sqlite "$FILE" $DB -t observations --if-exists append
done

echo "Database built successfully."
