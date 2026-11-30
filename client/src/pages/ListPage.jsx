import { useEffect, useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { api } from '../api';
import FilterBar from '../components/FilterBar';
import AppointmentCard from '../components/AppointmentCard';

export default function ListPage() {
  const location = useLocation();
  const [items, setItems] = useState([]);
  const [q, setQ] = useState('');
  const [status, setStatus] = useState('');
  const [concernType, setConcernType] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState(location.state?.message || '');

  // Debounce the search box so the list updates as the user types.
  const [debouncedQ, setDebouncedQ] = useState('');
  useEffect(() => {
    const t = setTimeout(() => setDebouncedQ(q.trim()), 300);
    return () => clearTimeout(t);
  }, [q]);

  useEffect(() => {
    setLoading(true);
    setError('');
    api.listAppointments({ q: debouncedQ, status, concern_type: concernType })
      .then(setItems)
      .catch(e => { setItems([]); setError(e.message); })
      .finally(() => setLoading(false));
  }, [debouncedQ, status, concernType]);

  const filtering = debouncedQ || status || concernType;

  return (
    <section>
      <div className="page-head">
        <h1>Appointments</h1>
        <Link className="btn btn-primary" to="/appointments/new">+ New Appointment</Link>
      </div>

      {notice && (
        <div className="notice" role="status">
          {notice}
          <button className="notice-close" onClick={() => setNotice('')} aria-label="Dismiss">×</button>
        </div>
      )}

      <FilterBar
        q={q} status={status} concernType={concernType}
        onQ={setQ} onStatus={setStatus} onConcernType={setConcernType}
      />

      {error && <p className="error" role="alert">{error} — is the API server running?</p>}
      {loading && <p className="muted">Loading…</p>}

      {!loading && !error && !items.length && (
        <p className="muted">
          {filtering ? 'No results match your search or filters.' : 'No appointments yet.'}
        </p>
      )}

      <div className="cards">
        {items.map(a => <AppointmentCard key={a.appointment_id} appointment={a} />)}
      </div>
    </section>
  );
}
