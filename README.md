# ZeroHunger database

PostgreSQL schema (26 tables, 3NF), sample data and example queries for the ZeroHunger food donation app.

## Files

| File | What it does |
|---|---|
| `schema.sql` | Creates all tables, keys and indexes. Run it on an **empty** database. |
| `zero_hunger_sample_seed.sql` | Loads reference data (statuses, allergens, categories) and fictional sample data. |
| `sample_queries.sql` | 15 read-only example queries that use the sample data. |

## Prerequisites

PostgreSQL 14 or newer, with the `psql` command available.

```
psql --version
```

On Windows, if the command is not found, add the PostgreSQL `bin` folder (for example `C:\Program Files\PostgreSQL\16\bin`) to your PATH, or use the "SQL Shell (psql)" from the Start menu.

## Quick start (local)

Run these from the folder that contains the files.

**1. Create an empty database**
```
createdb -U postgres fooddb
```

**2. Create the tables**
```
psql -U postgres -d fooddb -v ON_ERROR_STOP=1 -f schema.sql
```
You should see a list of `CREATE TABLE` and `CREATE INDEX` lines ending with `COMMIT`.

**3. Load the sample data using the seed file**


**4. Run the example queries using sample_queries.sql**




