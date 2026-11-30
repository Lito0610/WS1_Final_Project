import { Router } from 'express';
import { pool } from '../db.js';

export const router = Router();

const CONCERN_TYPES = ['academic', 'personal', 'career', 'financial', 'mental health', 'other'];
const STATUSES = ['requested', 'scheduled', 'completed', 'cancelled', 'no-show'];

const APPT_SELECT = `
  SELECT a.appointment_id, a.student_id, a.counselor_id, a.concern_type,
         a.student_message, a.status, a.appointment_date, a.start_time,
         a.follow_up_date, a.date_requested,
         s.student_number, s.course, u_student.name AS student_name,
         u_student.email AS student_email,
         u_counselor.name AS counselor_name
  FROM appointments a
  JOIN students s ON s.student_id = a.student_id
  JOIN users u_student ON u_student.user_id = s.user_id
  LEFT JOIN users u_counselor ON u_counselor.user_id = a.counselor_id
`;

const EDITABLE_FIELDS = [
  'student_id', 'counselor_id', 'concern_type', 'student_message',
  'status', 'appointment_date', 'start_time', 'follow_up_date',
];

function parseId(param) {
  const id = Number(param);
  return Number.isInteger(id) && id > 0 ? id : null;
}

function badRequest(res, errors) {
  return res.status(400).json({ error: 'Please fix the highlighted fields', errors });
}

function validate(body, { partial = false } = {}) {
  const errors = [];
  const out = {};
  const add = (msg) => errors.push(msg);

  if (!partial || body.student_id !== undefined) {
    const id = Number(body.student_id);
    if (!Number.isInteger(id) || id <= 0) add('Student is required');
    else out.student_id = id;
  }
  if (body.counselor_id !== undefined) {
    if (body.counselor_id === null || body.counselor_id === '') {
      out.counselor_id = null;
    } else {
      const id = Number(body.counselor_id);
      if (!Number.isInteger(id) || id <= 0) add('Counselor is invalid');
      else out.counselor_id = id;
    }
  } else if (!partial) {
    out.counselor_id = null;
  }
  if (!partial || body.concern_type !== undefined) {
    if (!CONCERN_TYPES.includes(body.concern_type)) add('Concern type is required');
    else out.concern_type = body.concern_type;
  }
  if (body.student_message !== undefined) {
    if (body.student_message !== null && String(body.student_message).length > 500)
      add('Student message must be 500 characters or fewer');
    else out.student_message = body.student_message || null;
  }
  if (!partial || body.status !== undefined) {
    if (!STATUSES.includes(body.status)) add('Status is invalid');
    else out.status = body.status;
  }
  const labels = {
    appointment_date: 'Appointment date',
    start_time: 'Start time',
    follow_up_date: 'Follow-up date',
  };
  for (const field of ['appointment_date', 'start_time', 'follow_up_date']) {
    if (body[field] !== undefined) {
      if (body[field] === '' || body[field] === null) out[field] = null;
      else if (Number.isNaN(Date.parse(field === 'start_time' ? `2000-01-01T${body[field]}` : body[field])))
        add(`${labels[field]} is invalid`);
      else out[field] = body[field];
    } else if (!partial) {
      out[field] = null;
    }
  }

  return { errors, value: out };
}

async function getAppointmentById(id) {
  const { rows } = await pool.query(`${APPT_SELECT} WHERE a.appointment_id = $1`, [id]);
  return rows[0] || null;
}

// GET /api/appointments?q=search&status=&concern_type=
router.get('/', async (req, res) => {
  const q = (req.query.q || '').trim();
  const clauses = [];
  const params = [];
  if (q) {
    clauses.push(`(u_student.name ILIKE $${params.length + 1}
             OR s.student_number ILIKE $${params.length + 1}
             OR a.concern_type ILIKE $${params.length + 1}
             OR a.status ILIKE $${params.length + 1})`);
    params.push(`%${q}%`);
  }
  if (STATUSES.includes(req.query.status)) {
    clauses.push(`a.status = $${params.length + 1}`);
    params.push(req.query.status);
  }
  if (CONCERN_TYPES.includes(req.query.concern_type)) {
    clauses.push(`a.concern_type = $${params.length + 1}`);
    params.push(req.query.concern_type);
  }
  const where = clauses.length ? `WHERE ${clauses.join(' AND ')}` : '';
  const { rows } = await pool.query(
    `${APPT_SELECT} ${where} ORDER BY a.date_requested DESC`, params);
  res.json(rows);
});

// GET /api/appointments/:id
router.get('/:id', async (req, res) => {
  const id = parseId(req.params.id);
  if (id === null) return res.status(400).json({ error: 'Invalid id.' });

  const { rows } = await pool.query(`${APPT_SELECT} WHERE a.appointment_id = $1`, [id]);
  if (!rows.length) return res.status(404).json({ error: 'Appointment not found.' });

  const { rows: notes } = await pool.query(
    'SELECT * FROM session_notes WHERE appointment_id = $1', [id]);
  res.json({ ...rows[0], session_note: notes[0] || null });
});

// POST /api/appointments
router.post('/', async (req, res) => {
  const { errors, value } = validate(req.body);
  if (errors.length) return badRequest(res, errors);

  try {
    const { rows } = await pool.query(
      `INSERT INTO appointments
         (student_id, counselor_id, concern_type, student_message, status,
          appointment_date, start_time, follow_up_date)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
       RETURNING appointment_id`,
      [value.student_id, value.counselor_id ?? null, value.concern_type,
       value.student_message ?? null, value.status,
       value.appointment_date ?? null, value.start_time ?? null,
       value.follow_up_date ?? null]);
    res.status(201).json(await getAppointmentById(rows[0].appointment_id));
  } catch (e) {
    if (e.code === '23503') return badRequest(res, ['Selected student or counselor does not exist']);
    if (e.code === '23514') return badRequest(res, ['Invalid value for appointment fields']);
    throw e;
  }
});

// PUT /api/appointments/:id
router.put('/:id', async (req, res) => {
  const id = parseId(req.params.id);
  if (id === null) return res.status(400).json({ error: 'Invalid id.' });

  const { errors, value } = validate(req.body, { partial: true });
  if (errors.length) return badRequest(res, errors);

  const fields = EDITABLE_FIELDS.filter(f => f in value);
  if (!fields.length) return badRequest(res, ['No fields to update']);

  const setClause = fields.map((f, i) => `${f} = $${i + 2}`).join(', ');
  const params = [id, ...fields.map(f => value[f])];

  try {
    const { rows } = await pool.query(
      `UPDATE appointments SET ${setClause} WHERE appointment_id = $1
       RETURNING appointment_id`, params);
    if (!rows.length) return res.status(404).json({ error: 'Appointment not found.' });
    res.json(await getAppointmentById(rows[0].appointment_id));
  } catch (e) {
    if (e.code === '23503') return badRequest(res, ['Selected student or counselor does not exist']);
    if (e.code === '23514') return badRequest(res, ['Invalid value for appointment fields']);
    throw e;
  }
});

// DELETE /api/appointments/:id
router.delete('/:id', async (req, res) => {
  const id = parseId(req.params.id);
  if (id === null) return res.status(400).json({ error: 'Invalid id.' });

  const { rows } = await pool.query(
    'DELETE FROM appointments WHERE appointment_id = $1 RETURNING appointment_id', [id]);
  if (!rows.length) return res.status(404).json({ error: 'Appointment not found.' });
  res.status(204).end();
});
