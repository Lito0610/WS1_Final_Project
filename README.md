# GCAMS — Guidance Counseling Appointment Management System

A web app for campus counselors to manage student counseling appointments:
request tracking, scheduling, session notes, referrals, and concern reports.

- **Live API:** https://ws-1-final-project.vercel.app
- **Live client:** https://ws-1-final-project-8u53.vercel.app

## Team & roles

| Name                 | Role                                      |
| -------------------- | ----------------------------------------- |
| John Lito Cultivo    | Full-stack (React, Express API, database) |
| _add your teammates_ | _frontend / backend / database_           |

## Tech stack

- **Front end:** React + Vite (`client/`)
- **Back end:** Node.js + Express REST API (`server/`)
- **Database:** PostgreSQL on Supabase (`database/`)

## Major table: `appointments`

The table users add rows to every day — it gets full CRUD. Everything it
points to (`students`, `users`, `session_notes`) is read-only lookup/detail data.

| Column             | Type           | Rules                                                                                                |
| ------------------ | -------------- | ---------------------------------------------------------------------------------------------------- |
| `appointment_id`   | `SERIAL`       | PK, auto-increment                                                                                   |
| `student_id`       | `INTEGER`      | NOT NULL, FK → `students.student_id` ON DELETE CASCADE                                               |
| `counselor_id`     | `INTEGER`      | NULL allowed, FK → `users.user_id` ON DELETE SET NULL                                                |
| `concern_type`     | `VARCHAR(30)`  | NOT NULL, CHECK IN (`academic`,`personal`,`career`,`financial`,`mental health`,`other`)              |
| `student_message`  | `VARCHAR(500)` | optional                                                                                             |
| `status`           | `VARCHAR(30)`  | NOT NULL DEFAULT `'requested'`, CHECK IN (`requested`,`scheduled`,`completed`,`cancelled`,`no-show`) |
| `appointment_date` | `DATE`         | optional                                                                                             |
| `start_time`       | `TIME`         | optional                                                                                             |
| `follow_up_date`   | `DATE`         | optional                                                                                             |
| `date_requested`   | `TIMESTAMPTZ`  | NOT NULL DEFAULT `CURRENT_TIMESTAMP`                                                                 |

Indexes: `(status, appointment_date)`, `(student_id, status)`.
Row-level security is enabled on every table, so Supabase's public Data API
cannot read or write anything — all access goes through the Express API.

## API routes

Base URL (production): `https://ws-1-final-project.vercel.app`

| Method | Route                     | Purpose                                                                | Success              | Errors        |
| ------ | ------------------------- | ---------------------------------------------------------------------- | -------------------- | ------------- |
| GET    | `/api/appointments`       | List, newest first; `?q=` search + `?status=`/`?concern_type=` filters | 200 + array          | 500           |
| GET    | `/api/appointments/:id`   | One record incl. session note                                          | 200 + object         | 400, 404, 500 |
| POST   | `/api/appointments`       | Create                                                                 | 201 + new record     | 400, 500      |
| PUT    | `/api/appointments/:id`   | Update                                                                 | 200 + updated record | 400, 404, 500 |
| DELETE | `/api/appointments/:id`   | Delete                                                                 | 204, no body         | 400, 404, 500 |
| GET    | `/api/lookups/students`   | Student dropdown options                                               | 200 + array          | 500           |
| GET    | `/api/lookups/counselors` | Counselor dropdown options                                             | 200 + array          | 500           |
| GET    | `/api/lookups`            | All form dropdown data in one call                                     | 200 + object         | 500           |
| GET    | `/api/health`             | Health check                                                           | 200                  | —             |

400 responses use `{ "error": "Please fix the highlighted fields", "errors": [...] }`.
All queries are parameterized (`$1, $2, …`); IDs are validated as positive
integers before reaching SQL; server-side validation runs on every POST/PUT.

## Run locally

```bash
# 1. Database (one-time): Supabase project → SQL Editor
#    run database/supabase_schema.sql, then database/seed.sql

# 2. API
cd server
npm install
cp .env.example .env        # fill in DATABASE_URL (Supabase → Settings → Database → Connection string)
npm run dev                 # http://localhost:4000

# 3. Client (new terminal)
cd client
npm install
cp .env.example .env        # VITE_API_URL=http://localhost:4000 (already the default)
npm run dev                 # http://localhost:5173
```

Seed logins all use password `password123` (e.g. `maria.santos@gcams.edu`).

## Environment variables

`server/.env`:

| Variable       | Purpose                                                     |
| -------------- | ----------------------------------------------------------- |
| `DATABASE_URL` | Supabase/Postgres connection string (secret — never commit) |
| `PORT`         | API port, default `4000`                                    |
| `CLIENT_URL`   | Allowed CORS origin (the deployed React URL)                |

`client/.env` (or Vercel env vars):

| Variable       | Purpose                                                           |
| -------------- | ----------------------------------------------------------------- |
| `VITE_API_URL` | Base URL of the API, e.g. `https://ws-1-final-project.vercel.app` |

## Database project → Supabase changes

| MySQL (original)                    | PostgreSQL (Supabase)                     | Why                                                                                   |
| ----------------------------------- | ----------------------------------------- | ------------------------------------------------------------------------------------- |
| `INT AUTO_INCREMENT PRIMARY KEY`    | `SERIAL PRIMARY KEY`                      | Postgres native auto-increment                                                        |
| `ENUM('a','b')`                     | `VARCHAR(30) CHECK (col IN (...))`        | Postgres enums are painful to alter; CHECK keeps the same rule                        |
| `TINYINT(1)`/`BOOLEAN`              | `BOOLEAN`                                 | Native type                                                                           |
| `DATETIME`/`TIMESTAMP`              | `TIMESTAMPTZ`                             | Stores UTC, avoids timezone bugs                                                      |
| `INT(11)`, `DOUBLE`                 | `INTEGER`, `DOUBLE PRECISION`             | Postgres has no display widths                                                        |
| `ENGINE=InnoDB`, charset, backticks | removed                                   | Postgres doesn't use them                                                             |
| `ON UPDATE CURRENT_TIMESTAMP`       | n/a — no `updated_at` column              | logic lives in the UPDATE route                                                       |
| triggers / stored procedures        | none existed                              | n/a                                                                                   |
| direct table access                 | `ENABLE ROW LEVEL SECURITY` on all tables | locks Supabase's public Data API; only the Express API (postgres role) can touch data |

Files: `database/db_project.sql` (original MySQL export),
`database/supabase_schema.sql` (Postgres conversion), `database/seed.sql`
(demo data), `database/supabase_export/` (per-table CSVs).

## Screenshots

### Appointments - Mobile view

![Appointments mobile view](docs/screenshots/appointments-mobile.png)

### Appointment form

![New appointment form](docs/screenshots/new-appointment.png)

### Appointments - Desktop view

![Appointments desktop view](docs/screenshots/appointments-desktop.png)
