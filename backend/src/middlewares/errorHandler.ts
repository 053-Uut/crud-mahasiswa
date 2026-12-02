import type { NextFunction, Request, Response } from 'express';
import { HttpError } from '../utils/HttpError.js';

/** Menangani semua error agar response tetap berbentuk JSON yang konsisten. */
export function errorHandler(error: unknown, _req: Request, res: Response, _next: NextFunction) {
  if (error instanceof HttpError) {
    res.status(error.statusCode).json({
      success: false,
      message: error.message,
      ...(error.details !== undefined ? { errors: error.details } : {}),
    });
    return;
  }

  // Error dari express.json() ketika body bukan JSON valid.
  if (error instanceof SyntaxError && 'body' in error) {
    res.status(400).json({
      success: false,
      message: 'Format JSON pada request tidak valid',
    });
    return;
  }

  console.error('[ERROR]', error);
  res.status(500).json({
    success: false,
    message: 'Terjadi kesalahan pada server',
  });
}

/** Response untuk endpoint yang tidak ditemukan. */
export function notFoundHandler(req: Request, res: Response) {
  res.status(404).json({
    success: false,
    message: `Endpoint ${req.method} ${req.originalUrl} tidak ditemukan`,
  });
}
