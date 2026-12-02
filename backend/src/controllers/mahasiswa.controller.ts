import type { NextFunction, Request, Response } from 'express';
import { mahasiswaSchema, formatZodErrors } from '../validators/mahasiswa.validator.js';
import { mahasiswaService } from '../services/mahasiswa.service.js';
import { HttpError } from '../utils/HttpError.js';

/** Mengubah parameter id menjadi angka yang valid. */
function parseId(value: string | string[] | undefined): number {
  const raw = Array.isArray(value) ? value[0] : value;
  const id = Number(raw);
  if (!raw || !Number.isInteger(id) || id <= 0) {
    throw new HttpError(400, 'ID mahasiswa tidak valid');
  }
  return id;
}

export const mahasiswaController = {
  /** GET /api/mahasiswa */
  async getAll(req: Request, res: Response, next: NextFunction) {
    try {
      const search = typeof req.query.search === 'string' ? req.query.search : undefined;
      const data = await mahasiswaService.findAll(search);

      res.status(200).json({
        success: true,
        message: 'Data mahasiswa berhasil diambil',
        data,
        meta: { total: data.length },
      });
    } catch (error) {
      next(error);
    }
  },

  /** GET /api/mahasiswa/:id */
  async getById(req: Request, res: Response, next: NextFunction) {
    try {
      const id = parseId(req.params.id);
      const data = await mahasiswaService.findById(id);

      res.status(200).json({
        success: true,
        message: 'Detail mahasiswa berhasil diambil',
        data,
      });
    } catch (error) {
      next(error);
    }
  },

  /** POST /api/mahasiswa */
  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const parsed = mahasiswaSchema.safeParse(req.body);
      if (!parsed.success) {
        throw new HttpError(400, 'Validasi input gagal', formatZodErrors(parsed.error));
      }

      const data = await mahasiswaService.create(parsed.data);

      res.status(201).json({
        success: true,
        message: 'Mahasiswa berhasil ditambahkan',
        data,
      });
    } catch (error) {
      next(error);
    }
  },

  /** PUT /api/mahasiswa/:id */
  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const id = parseId(req.params.id);
      const parsed = mahasiswaSchema.safeParse(req.body);
      if (!parsed.success) {
        throw new HttpError(400, 'Validasi input gagal', formatZodErrors(parsed.error));
      }

      const data = await mahasiswaService.update(id, parsed.data);

      res.status(200).json({
        success: true,
        message: 'Data mahasiswa berhasil diperbarui',
        data,
      });
    } catch (error) {
      next(error);
    }
  },

  /** DELETE /api/mahasiswa/:id */
  async remove(req: Request, res: Response, next: NextFunction) {
    try {
      const id = parseId(req.params.id);
      const data = await mahasiswaService.remove(id);

      res.status(200).json({
        success: true,
        message: 'Mahasiswa berhasil dihapus',
        data,
      });
    } catch (error) {
      next(error);
    }
  },
};
