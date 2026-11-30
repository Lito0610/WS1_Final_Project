# GCAMS — Guidance Counseling Appointment Management System

React (Vite) front end + Node/Express REST API + PostgreSQL on Supabase.
Full CRUD on the `appointments` table; `students`, `users`, `session_notes`,
`referrals`, `concern_reports`, `risk_rules`, `risk_scores`, `notifications`,
and `audit_logs` are read-only lookup/detail data.

## Project layout

```
database/
  db_project.sql        original MySQL export
  supabase_schema.sql   PostgreSQL conversion (run in Supabase SQL Editor)
  seed.sql              demo data (run after schema)
server/                 Express REST API  → /api/appointments, /api/lookups
client/                 React + Vite SPA
```

## API routes (appointments)

| Method | Route                 | Description                                   |
| ------ | --------------------- | --------------------------------------------- |
| GET    | /api/appointments?q=  | List + search (student, number, type, status) |
| GET    | /api/appointments/:id | Detail incl. session note                     |
| POST   | /api/appointments     | Create (201) / 400 validation                 |
| PUT    | /api/appointments/:id | Update / 404 if missing                       |
| DELETE | /api/appointments/:id | Delete / 204, 404 if missing                  |
| GET    | /api/lookups          | Dropdown data (students, counselors, enums)   |

All queries use parameterized placeholders (`$1, $2, …`). Validation runs
in the browser and again in the route handlers. The UI renders user input
as text only (React escapes it by default).

## Setup

1. **Supabase**: create a project → SQL Editor → run `database/supabase_schema.sql`,
   then `database/seed.sql`. All seed logins use password `password123`.
2. **API**: `cd server && npm install`, copy `.env.example` to `.env`,
   set `DATABASE_URL` to your Supabase connection string (Project Settings →
   Database → Connection string), then `npm run dev`.
3. **Client**: `cd client && npm install && npm run dev`. For production
   builds set `VITE_API_URL` to your deployed API URL.

## Hosting

- API: deploy `server/` to Supabase Set `DATABASE_URL`
  and `PORT` env vars. Enable CORS already handled by `cors()`.
- Client: `npm run build` in `client/`, deploy `dist/` to Vercel with `VITE_API_URL` pointing at the API.
