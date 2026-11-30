import express from 'express';
import cors from 'cors';
import { router as appointmentsRouter } from './routes/appointments.js';
import { router as lookupsRouter } from './routes/lookups.js';

const app = express();
app.use(cors());
app.use(express.json());

app.get('/api/health', (req, res) => res.json({ ok: true }));
app.use('/api/appointments', appointmentsRouter);
app.use('/api/lookups', lookupsRouter);

app.use((req, res) => res.status(404).json({ error: 'Not found.' }));

// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Internal server error.' });
});

const port = process.env.PORT || 4000;
app.listen(port, () => console.log(`API listening on http://localhost:${port}`));
