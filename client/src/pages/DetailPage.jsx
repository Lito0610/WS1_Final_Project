import { useEffect, useState } from 'react';
import { Link, useParams, useNavigate } from 'react-router-dom';
import { api } from '../api';
import { statusBadge, fmtDate, fmtDateTime } from '../utils.jsx';

export default function DetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [appt, setAppt] = useState(null);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    api.getAppointment(id).then(setAppt).catch(e => setError(e.message));
  }, [id]);

  async function handleDelete() {
    try {
      await api.deleteAppointment(id);
      navigate('/', { state: { message: 'Appointment deleted.' } });
    } catch (e) {
      setError(e.message);
      setConfirmDelete(false);
    }
  }

  if (error) {
    return (
      <section>
        <div className="panel">
          <h2>{error.includes('not found') ? 'Appointment not found' : 'Something went wrong'}</h2>
          <p className="muted">
            {error.includes('not found')
              ? `There is no appointment with ID ${id}. It may have been deleted.`
              : `${error} — is the API server running?`}
          </p>
          <Link className="btn" to="/">Back to appointments</Link>
        </div>
      </section>
    );
  }
  if (!appt) return <p className="muted">Loading…</p>;

  const fields = [
    ['Student', `${appt.student_name} (${appt.student_number})`],
    ['Counselor', appt.counselor_name || 'Unassigned'],
    ['Concern type', appt.concern_type],
    ['Status', appt.status],
    ['Appointment date', fmtDate(appt.appointment_date)],
    ['Start time', appt.start_time || '—'],
    ['Follow-up date', fmtDate(appt.follow_up_date)],
    ['Date requested', fmtDateTime(appt.date_requested)],
  ];

  return (
    <section>
      <div className="page-head">
        <h1>Appointment #{appt.appointment_id}</h1>
        <div className="actions">
          <Link className="btn" to={`/appointments/${id}/edit`}>Edit</Link>
          <button className="btn btn-danger" onClick={() => setConfirmDelete(true)}>Delete</button>
        </div>
      </div>

      {statusBadge(appt.status)}

      <dl className="detail-grid">
        {fields.map(([k, v]) => (
          <div key={k} className="detail-item">
            <dt>{k}</dt>
            <dd>{v}</dd>
          </div>
        ))}
      </dl>

      {appt.student_message && (
        <div className="panel">
          <h2>Student message</h2>
          <p>{appt.student_message}</p>
        </div>
      )}

      {appt.session_note && (
        <div className="panel">
          <h2>Session note ({appt.session_note.concern_level})</h2>
          <p>{appt.session_note.notes}</p>
          <p className="muted">Recorded {fmtDateTime(appt.session_note.created_at)}</p>
        </div>
      )}

      {confirmDelete && (
        <div className="modal-backdrop" onClick={() => setConfirmDelete(false)}>
          <div className="modal" onClick={e => e.stopPropagation()}>
            <h2>Delete appointment?</h2>
            <p>This will permanently delete appointment #{appt.appointment_id} for {appt.student_name}. This cannot be undone.</p>
            <div className="modal-actions">
              <button className="btn" onClick={() => setConfirmDelete(false)}>Cancel</button>
              <button className="btn btn-danger" onClick={handleDelete}>Delete</button>
            </div>
          </div>
        </div>
      )}
    </section>
  );
}
