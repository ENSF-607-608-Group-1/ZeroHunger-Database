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

**3. Load the sample data**
```
psql -U postgres -d fooddb -v ON_ERROR_STOP=1 -f seed.sql
```
You should see `INSERT 0 n` lines ending with `COMMIT`. Run this only once (see "Start over" below).

**4. Run the example queries**
```
psql -U postgres -d fooddb -f sample_queries.sql
```

`-v ON_ERROR_STOP=1` makes `psql` stop at the first error. Both files run in a single transaction, so a failed run leaves nothing behind.

**Using pgAdmin instead:** create a database named `fooddb`, right-click it, choose Query Tool, open each file in turn (`schema.sql`, then `seed.sql`, then `sample_queries.sql`) and press F5.

## Check that it worked

Open a session:
```
psql -U postgres -d fooddb
```
Then:
```
\dt
```
This lists 26 tables. The first query in `sample_queries.sql` also shows row counts (5 users, 4 donations, 2 events, and so on).

## Start over

To wipe a development database and reload everything:
```
psql -U postgres -d fooddb -f reset.sql
psql -U postgres -d fooddb -v ON_ERROR_STOP=1 -f schema.sql
psql -U postgres -d fooddb -v ON_ERROR_STOP=1 -f seed.sql
```
`reset.sql` deletes all data. Never run it on a production database.

## Sample queries

| Query | Shows |
|---|---|
| Q1 | Row counts for the main tables |
| Q2 | Users with city and province (joined from `PostalCode`) |
| Q3 | Donations with status, event and number of food items |
| Q4 | Food items with their allergens and categories |
| Q5 | Pending donations that are safe for one user (skips allergens they avoid) |
| Q6 | Upcoming distribution events with full address |
| Q7 | Event participants and their roles |
| Q8 | Newest notifications for one user |
| Q9 | A conversation with sender names and read status |
| Q10 | An organization with all contact emails and phone numbers |
| Q11 | Organization members and roles |
| Q12 | Activity feed (donations and events) |
| Q13 | Donations per status |
| Q14 | A user's preferences with allergens avoided and categories liked |
| Q15 | Users per city |

To run just one, copy it into `psql` or the pgAdmin Query Tool.

## Try the constraints (optional)

Each block ends with `ROLLBACK`, so nothing is saved. After an error, `psql` needs the `ROLLBACK` before the next command.

```sql
-- 1. Unique names: expect "duplicate key value violates unique constraint"
BEGIN;
INSERT INTO Allergen (Name) VALUES ('Peanuts');
ROLLBACK;

-- 2. Event times: expect "violates check constraint"
BEGIN;
INSERT INTO DistributionEvent (EventType, TimeStart, TimeEnd, LocationID)
SELECT 'Test', now(), now() - interval '1 hour', LocationID FROM Locations LIMIT 1;
ROLLBACK;

-- 3. Referenced rows are protected: expect "violates foreign key constraint"
BEGIN;
DELETE FROM Users WHERE Email = 'ava.donor@example.com';
ROLLBACK;

-- 4. Cascade: deleting a post deletes its tags (expect 0)
BEGIN;
DELETE FROM Posts WHERE Title = 'Weekly bakery donation';
SELECT COUNT(*) FROM Tags WHERE TagLabel = 'bakery';
ROLLBACK;
```

## Cloud SQL (dev, staging, production)

- Run `schema.sql` once on the **empty** database, for example in Cloud SQL Studio, or from a terminal:
  ```
  gcloud sql connect <instance> --user=postgres --database=<database>
  \i schema.sql
  ```
- **Do not load `seed.sql` in production.** Only Part 1 of that file (reference data: donation statuses, allergens, food categories) belongs there. Copy Part 1 into its own file and run that.
- If you use Firebase SQL Connect and recreate the tables, run `firebase dataconnect:sql:setup` again so SQL Connect has permissions on the new tables.
- Keep passwords and connection strings out of the repo.

## Notes

- Every sample person, email, phone number and address is fictional.
- `seed.sql` never hard-codes IDs. It links rows by email, name, postal code and title, so it works whether your ID columns are `bigint` identity or `UUID`.
- The seed and queries match the table and column names in `schema.sql`. If you rename tables or columns, update them too.
- The user table is called `Users`, not `User`, because `USER` is a reserved word in PostgreSQL.

## Troubleshooting

| Message | Cause and fix |
|---|---|
| `psql: command not found` / "not recognized" | `psql` is not on your PATH. See Prerequisites. |
| `password authentication failed` | Wrong `postgres` password. It is the one you set when installing PostgreSQL. |
| `database "fooddb" does not exist` | Run the `createdb` step first, or check that you are connected to the right server. |
| `relation "..." already exists` | `schema.sql` was run twice. Use the "Start over" steps. |
| `duplicate key value violates unique constraint` while loading `seed.sql` | The seed was already loaded. Use the "Start over" steps. |
| `relation "..." does not exist` | You skipped a step, or `schema.sql` was changed and a table name no longer matches. |
| `null value in column ... violates not-null constraint` while loading `seed.sql` | The schema was changed and no longer matches the seed. Compare column names and required columns. |
| `permission denied` (Cloud SQL) | You are not signed in as a user that owns the tables, for example `postgres`. |
