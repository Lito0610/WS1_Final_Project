const STATUSES = ['requested', 'scheduled', 'completed', 'cancelled', 'no-show'];
const CONCERN_TYPES = ['academic', 'personal', 'career', 'financial', 'mental health', 'other'];

export default function FilterBar({ q, status, concernType, onQ, onStatus, onConcernType }) {
  return (
    <div className="filters">
      <input
        type="search"
        placeholder="Search by student, number, type, or status…"
        value={q}
        onChange={e => onQ(e.target.value)}
        aria-label="Search appointments"
      />
      <select value={status} onChange={e => onStatus(e.target.value)} aria-label="Filter by status">
        <option value="">All statuses</option>
        {STATUSES.map(s => <option key={s} value={s}>{s}</option>)}
      </select>
      <select value={concernType} onChange={e => onConcernType(e.target.value)} aria-label="Filter by concern type">
        <option value="">All concern types</option>
        {CONCERN_TYPES.map(t => <option key={t} value={t}>{t}</option>)}
      </select>
    </div>
  );
}
