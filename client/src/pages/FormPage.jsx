import { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { api } from '../api';

const EMPTY = {
  student_id: '', counselor_id: '', concern_type: '', student_message: '',
  status: 'requested', appointment_date: '', start_time: '', follow_up_date: '',
};

function toTimeInput(t) {
  return t ? String(t).slice(0, 5) : '';
}
function toDateInput(d) {
  return d ? String(d).slice(0, 10) : '';
}

export default function FormPage() {
  const { id } = useParams();
  const isEdit = Boolean(id);
  const navigate = useNavigate();
  const [lookups, setLookups] = useState(null);
  const [form, setForm] = useState(EMPTY);
  const [errors, setErrors] = useState({});
  const [serverErrors, setServerErrors] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([api.getLookups(), isEdit ? api.getAppointment(id) : Promise.resolve(null)])
      .then(([lk, appt]) => {
        setLookups(lk);
        if (appt) {
          setForm({
            student_id: String(appt.student_id),
            counselor_id: appt.counselor_id ? String(appt.counselor_id) : '',
            concern_type: appt.concern_type,
            student_message: appt.student_message || '',
            status: appt.status,
            appointment_date: toDateInput(appt.appointment_date),
            start_time: toTimeInput(appt.start_time),
            follow_up_date: toDateInput(appt.follow_up_date),
          });
        }
      })
      .catch(e => setServerErrors([e.message]))
      .finally(() => setLoading(false));
  }, [id, isEdit]);

  function set(field, value) {
    setForm(f => ({ ...f, [field]: value }));
    setErrors(e => ({ ...e, [field]: undefined }));
  }

  function validate() {
    const errs = {};
    if (!form.student_id) errs.student_id = 'Please select a student.';
    if (!lookups?.concern_types.includes(form.concern_type))
      errs.concern_type = 'Please select a concern type.';
    if (!lookups?.statuses.includes(form.status))
      errs.status = 'Please select a status.';
    if (form.student_message.length > 500)
      errs.student_message = 'Message must be 500 characters or fewer.';
    for (const f of ['appointment_date', 'follow_up_date']) {
      if (form[f] && Number.isNaN(Date.parse(form[f]))) errs[f] = 'Invalid date.';
    }
    if (form.start_time && !/^([01]\d|2[0-3]):[0-5]\d$/.test(form.start_time))
      errs.start_time = 'Invalid time.';
    setErrors(errs);
    return !Object.keys(errs).length;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setServerErrors([]);
    if (!validate()) return;

    const body = {
      student_id: Number(form.student_id),
      counselor_id: form.counselor_id ? Number(form.counselor_id) : null,
      concern_type: form.concern_type,
      student_message: form.student_message || null,
      status: form.status,
      appointment_date: form.appointment_date || null,
      start_time: form.start_time || null,
      follow_up_date: form.follow_up_date || null,
    };

    try {
      if (isEdit) {
        await api.updateAppointment(id, body);
        navigate('/', { state: { message: 'Appointment updated.' } });
      } else {
        await api.createAppointment(body);
        navigate('/', { state: { message: 'Appointment created.' } });
      }
    } catch (err) {
      setServerErrors(err.errors || [err.message]);
    }
  }

  if (loading) return <p className="muted">Loading…</p>;

  return (
    <section>
      <div className="page-head">
        <h1>{isEdit ? 'Edit Appointment' : 'New Appointment'}</h1>
      </div>

      {serverErrors.length > 0 && (
        <div className="error-box" role="alert">
          <p><strong>Please fix the highlighted fields</strong></p>
          <ul>
            {serverErrors.map((m, i) => <li key={i}>{m}</li>)}
          </ul>
        </div>
      )}

      <form className="form" onSubmit={handleSubmit} noValidate>
        <label>
          Student <span className="req">*</span>
          <select value={form.student_id} onChange={e => set('student_id', e.target.value)}>
            <option value="">— Select student —</option>
            {lookups?.students.map(s => (
              <option key={s.student_id} value={s.student_id}>
                {s.name} ({s.student_number}) — {s.course}, {s.year_level}-{s.section}
              </option>
            ))}
          </select>
          {errors.student_id && <small className="error">{errors.student_id}</small>}
        </label>

        <label>
          Counselor
          <select value={form.counselor_id} onChange={e => set('counselor_id', e.target.value)}>
            <option value="">— Unassigned —</option>
            {lookups?.counselors.map(c => (
              <option key={c.user_id} value={c.user_id}>{c.name}</option>
            ))}
          </select>
          {errors.counselor_id && <small className="error">{errors.counselor_id}</small>}
        </label>

        <div className="form-row">
          <label>
            Concern type <span className="req">*</span>
            <select value={form.concern_type} onChange={e => set('concern_type', e.target.value)}>
              <option value="">— Select —</option>
              {lookups?.concern_types.map(t => (
                <option key={t} value={t}>{t}</option>
              ))}
            </select>
            {errors.concern_type && <small className="error">{errors.concern_type}</small>}
          </label>

          <label>
            Status <span className="req">*</span>
            <select value={form.status} onChange={e => set('status', e.target.value)}>
              {lookups?.statuses.map(s => (
                <option key={s} value={s}>{s}</option>
              ))}
            </select>
            {errors.status && <small className="error">{errors.status}</small>}
          </label>
        </div>

        <label>
          Student message
          <textarea
            rows="4"
            maxLength="500"
            value={form.student_message}
            onChange={e => set('student_message', e.target.value)}
            placeholder="What does the student want to discuss?"
          />
          <small className="muted">{form.student_message.length}/500</small>
          {errors.student_message && <small className="error">{errors.student_message}</small>}
        </label>

        <div className="form-row form-row-3">
          <label>
            Appointment date
            <input type="date" value={form.appointment_date}
              onChange={e => set('appointment_date', e.target.value)} />
            {errors.appointment_date && <small className="error">{errors.appointment_date}</small>}
          </label>
          <label>
            Start time
            <input type="time" value={form.start_time}
              onChange={e => set('start_time', e.target.value)} />
            {errors.start_time && <small className="error">{errors.start_time}</small>}
          </label>
          <label>
            Follow-up date
            <input type="date" value={form.follow_up_date}
              onChange={e => set('follow_up_date', e.target.value)} />
            {errors.follow_up_date && <small className="error">{errors.follow_up_date}</small>}
          </label>
        </div>

        <div className="form-actions">
          <button className="btn btn-primary" type="submit">
            {isEdit ? 'Save changes' : 'Create appointment'}
          </button>
          <button className="btn" type="button" onClick={() => navigate(-1)}>Cancel</button>
        </div>
      </form>
    </section>
  );
}
