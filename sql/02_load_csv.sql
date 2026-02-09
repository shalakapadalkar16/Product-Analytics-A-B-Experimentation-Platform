\copy users FROM 'data/processed/users.csv' WITH (FORMAT csv, HEADER true);
\copy sessions FROM 'data/processed/sessions.csv' WITH (FORMAT csv, HEADER true);
\copy events FROM 'data/processed/events.csv' WITH (FORMAT csv, HEADER true);
\copy purchases FROM 'data/processed/purchases.csv' WITH (FORMAT csv, HEADER true);