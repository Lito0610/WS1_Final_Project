import { BrowserRouter, Routes, Route, NavLink } from 'react-router-dom';
import ListPage from './pages/ListPage';
import DetailPage from './pages/DetailPage';
import FormPage from './pages/FormPage';
import './App.css';

export default function App() {
  return (
    <BrowserRouter>
      <header className="topbar">
        <span className="brand">GCAMS</span>
        <nav>
          <NavLink to="/" end>Appointments</NavLink>
          <NavLink to="/appointments/new">+ New</NavLink>
        </nav>
      </header>
      <main className="container">
        <Routes>
          <Route path="/" element={<ListPage />} />
          <Route path="/appointments/new" element={<FormPage />} />
          <Route path="/appointments/:id" element={<DetailPage />} />
          <Route path="/appointments/:id/edit" element={<FormPage />} />
        </Routes>
      </main>
    </BrowserRouter>
  );
}
