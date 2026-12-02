import cors from 'cors';
import express from 'express';
import { env } from './config/env.js';
import mahasiswaRoutes from './routes/mahasiswa.routes.js';
import { errorHandler, notFoundHandler } from './middlewares/errorHandler.js';

export const app = express();

/** Daftar origin yang diizinkan, dipisahkan koma pada CORS_ORIGIN. */
const allowedOrigins = env.corsOrigin
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

app.use(
  cors({
    origin(origin, callback) {
      // Request tanpa origin (Postman, curl, aplikasi mobile) tetap diizinkan.
      if (!origin || allowedOrigins.includes(origin)) {
        callback(null, true);
        return;
      }
      callback(new Error(`Origin ${origin} tidak diizinkan oleh CORS`));
    },
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  }),
);

app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));

// Log sederhana setiap request agar mudah memantau integrasi dari Flutter.
app.use((req, res, next) => {
  const mulai = Date.now();
  res.on('finish', () => {
    console.log(
      `[HTTP] ${req.method} ${req.originalUrl} -> ${res.statusCode} (${Date.now() - mulai}ms)`,
    );
  });
  next();
});

// Endpoint health check untuk memastikan server hidup.
app.get('/api/health', (_req, res) => {
  res.status(200).json({
    success: true,
    message: 'Server REST API CRUD Mahasiswa berjalan',
    data: { timestamp: new Date().toISOString() },
  });
});

app.use('/api/mahasiswa', mahasiswaRoutes);

app.use(notFoundHandler);
app.use(errorHandler);
