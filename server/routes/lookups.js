import { Router } from 'express';
import { pool } from '../db.js';

export const router = Router();

// GET /api/students — dropdown options for the student field
router.get('/students', async (req, res) => {
  const { rows } = await pool.query(
    `SELECT s.student_id, s.student_number, u.name, s.course, s.year_level, s.section
     FROM students s JOIN users u ON u.user_id = s.user_id
     ORDER BY u.name`);
  res.json(rows);
});

// GET /api/counselors — dropdown options for the counselor field
router.get('/counselors', async (req, res) => {
  const { rows } = await pool.query(
    `SELECT user_id, name FROM users WHERE role = 'counselor' ORDER BY name`);
  res.json(rows);
});

// GET /api/lookups — everything the forms need in one call
router.get('/', async (req, res) => {
  const [students, counselors] = await Promise.all([
    pool.query(
      `SELECT s.student_id, s.student_number, u.name, s.course, s.year_level, s.section
       FROM students s JOIN users u ON u.user_id = s.user_id
       ORDER BY u.name`),
    pool.query(
      `SELECT user_id, name FROM users WHERE role = 'counselor' ORDER BY name`),
  ]);
  res.json({
    students: students.rows,
    counselors: counselors.rows,
    concern_types: ['academic', 'personal', 'career', 'financial', 'mental health', 'other'],
    statuses: ['requested', 'scheduled', 'completed', 'cancelled', 'no-show'],
  });
});
