import { Link } from 'react-router-dom';
import { statusBadge, fmtDate } from '../utils.jsx';

export default function AppointmentCard({ appointment }) {
  const a = appointment;
  return (
    <Link to={`/appointments/${a.appointment_id}`} className="card">
      <div className="card-top">
        <strong>{a.student_name}</strong>
        {statusBadge(a.status)}
      </div>
      <div className="muted">{a.student_number} · {a.course}</div>
      <div className="card-meta">
        <span>{a.concern_type}</span>
        <span>{fmtDate(a.appointment_date)}</span>
      </div>
    </Link>
  );
}
