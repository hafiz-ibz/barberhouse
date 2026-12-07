import 'dotenv/config';
import cors from 'cors';
import express from 'express';
import errorHandler from './middleware/error-middleware';
import authRoutes from './routes/auth-routes';
import bookingRoutes from './routes/booking-routes';
import serviceRoutes from './routes/service-routes';

const app = express();
app.use(cors());
app.use(express.json());

app.get('/', (_req, res) => res.json({ success: true, message: 'BarberHouse API berjalan' }));
app.use('/api/auth', authRoutes);
app.use('/api/services', serviceRoutes);
app.use('/api/bookings', bookingRoutes);

app.use((_req, res) =>
  res.status(404).json({ success: false, message: 'Endpoint tidak ditemukan', errors: null })
);
app.use(errorHandler);

const PORT = Number(process.env.PORT) || 3000;
app.listen(PORT, '0.0.0.0', () => console.log(`BarberHouse API jalan di port ${PORT}`));
