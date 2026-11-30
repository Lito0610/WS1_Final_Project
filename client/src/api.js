// Online: the Vercel API URL. Locally: falls back to your laptop's Express.
const API = (import.meta.env.VITE_API_URL || "http://localhost:3000") + "/api";

async function request(path, options = {}) {
  const res = await fetch(`${BASE}${path}`, {
    headers: { "Content-Type": "application/json" },
    ...options,
  });
  if (res.status === 204) return null;
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(data.error || `Request failed (${res.status})`);
    err.errors = data.errors;
    err.status = res.status;
    throw err;
  }
  return data;
}

export const api = {
  listAppointments: ({ q = "", status = "", concern_type = "" } = {}) => {
    const params = new URLSearchParams();
    if (q) params.set("q", q);
    if (status) params.set("status", status);
    if (concern_type) params.set("concern_type", concern_type);
    const qs = params.toString();
    return request(`/api/appointments${qs ? `?${qs}` : ""}`);
  },
  getAppointment: (id) => request(`/api/appointments/${id}`),
  createAppointment: (body) =>
    request("/api/appointments", {
      method: "POST",
      body: JSON.stringify(body),
    }),
  updateAppointment: (id, body) =>
    request(`/api/appointments/${id}`, {
      method: "PUT",
      body: JSON.stringify(body),
    }),
  deleteAppointment: (id) =>
    request(`/api/appointments/${id}`, { method: "DELETE" }),
  getLookups: () => request("/api/lookups"),
  getStudents: () => request("/api/lookups/students"),
  getCounselors: () => request("/api/lookups/counselors"),
};
